import Domain
import Foundation
import OSLog
import SwiftData

extension ModelContainer {
    /// - Parameter url: 비우면 앱의 기본 위치에 저장한다.
    static func momsNagging(at url: URL? = nil) throws -> ModelContainer {
        let schema = Schema(versionedSchema: StorageSchemaV1.self)
        let configuration = if let url {
            ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
        } else {
            ModelConfiguration(schema: schema, cloudKitDatabase: .none)
        }
        return try ModelContainer(for: schema, configurations: configuration)
    }
}

extension ModelContext {
    /// 저장한 것을 모두 지운다. 하나라도 지우지 못하면 그대로 둔다.
    func eraseAll() throws {
        try saveOrRollback {
            for model in StorageSchemaV1.models { try deleteAll(model) }
        }
    }

    private func deleteAll<Model: PersistentModel>(_ type: Model.Type) throws {
        // 한꺼번에 지우는 `delete(model:)`는 되돌릴 수 없어서 하나씩 지운다.
        try fetch(FetchDescriptor<Model>()).forEach(delete)
    }
}

enum StorageError: Error {
    /// 저장된 기록을 열지 못했다.
    case notOpened
    /// 저장된 값이 있지만 읽을 수 없다.
    case unreadableProfile
}

struct SwiftDataProfileRepository: ProfileRepository {
    /// `mainContext`는 컨테이너를 붙잡아 두지 않아서 컨테이너를 직접 갖고 있는다.
    let container: ModelContainer
    private var context: ModelContext { container.mainContext }

    func load() throws -> UserProfile? {
        guard let model = try storedModel() else { return nil }
        guard let profile = model.value else { throw StorageError.unreadableProfile }
        return profile
    }

    func save(_ profile: UserProfile) throws {
        try context.saveOrRollback {
            let model = try storedModel() ?? context.inserted(ProfileModel())
            model.update(from: profile)
        }
    }

    private func storedModel() throws -> ProfileModel? {
        var descriptor = FetchDescriptor<ProfileModel>(sortBy: [SortDescriptor(\.createdAt)])
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }
}

struct SwiftDataScheduleRepository: ScheduleRepository {
    let container: ModelContainer
    private var context: ModelContext { container.mainContext }

    private static let logger = Logger(subsystem: "MomsNagging", category: "Storage")

    func load() throws -> Schedule {
        let todos = try context.fetch(FetchDescriptor<TodoModel>(sortBy: [SortDescriptor(\.createdAt)]))
        let habits = try context.fetch(FetchDescriptor<HabitModel>(sortBy: [SortDescriptor(\.createdAt)]))
        let schedule = Schedule(todos: todos.compactMap(\.value), habits: habits.compactMap(\.value))

        let unreadable = todos.count - schedule.todos.count + habits.count - schedule.habits.count
        if unreadable > 0 {
            Self.logger.error("읽을 수 없는 일정 \(unreadable)개를 건너뛰었다")
        }
        return schedule
    }

    func save(_ schedule: Schedule, replacing old: Schedule) throws {
        try context.saveOrRollback {
            let todos = Changes(from: old.todos, to: schedule.todos)
            for todo in todos.changed {
                let model = try storedTodo(todo.id) ?? context.inserted(TodoModel(id: todo.id))
                model.update(from: todo)
            }
            for id in todos.removedIDs {
                if let model = try storedTodo(id) { context.delete(model) }
            }

            let habits = Changes(from: old.habits, to: schedule.habits)
            for habit in habits.changed {
                let model = try storedHabit(habit.id) ?? context.inserted(HabitModel(id: habit.id))
                update(model, from: habit)
            }
            for id in habits.removedIDs {
                if let model = try storedHabit(id) { context.delete(model) }
            }
        }
    }

    private func storedTodo(_ id: UUID) throws -> TodoModel? {
        try context.fetch(FetchDescriptor<TodoModel>(predicate: #Predicate { $0.id == id })).first
    }

    private func storedHabit(_ id: UUID) throws -> HabitModel? {
        try context.fetch(FetchDescriptor<HabitModel>(predicate: #Predicate { $0.id == id })).first
    }

    private func update(_ model: HabitModel, from habit: Habit) {
        model.deletedFrom = habit.deletedFrom?.storageValue
        model.position = habit.position

        if (model.plans ?? []).compactMap(\.value).sorted(by: { $0.startDay < $1.startDay }) != habit.plans {
            model.plans?.forEach(context.delete)
            model.plans = habit.plans.map(HabitPlanModel.init)
        }

        var remaining = habit.records
        for record in model.records ?? [] {
            if let day = CalendarDay(storageValue: record.day), let kind = remaining.removeValue(forKey: day) {
                record.kind = kind.storageValue
            } else {
                context.delete(record)
            }
        }
        for (day, kind) in remaining {
            let record = context.inserted(HabitRecordModel())
            record.day = day.storageValue
            record.kind = kind.storageValue
            record.habit = model
        }
    }
}

struct SwiftDataGradeRepository: GradeRepository {
    let container: ModelContainer
    private var context: ModelContext { container.mainContext }

    func load() throws -> GradeBook {
        let models = try context.fetch(FetchDescriptor<GradeModel>())
        let grades = models.compactMap(\.value)
        return GradeBook(
            grades: Dictionary(grades.map { ($0.monday, $0.grade) }) { first, _ in first },
            unseenMondays: Set(grades.filter(\.isUnseen).map(\.monday)),
            ungradedMondays: Set(models.compactMap(\.ungradedMonday))
        )
    }

    func save(_ book: GradeBook, replacing old: GradeBook) throws {
        try context.saveOrRollback {
            let dropped = old.ungradedMondays.subtracting(book.ungradedMondays)
                .union(old.grades.keys.filter { book.grades[$0] == nil })
            for monday in dropped {
                try stored(monday).map(context.delete)
            }
            for monday in book.ungradedMondays.subtracting(old.ungradedMondays) {
                context.insert(GradeModel(monday: monday.storageValue, grade: "", isUnseen: false))
            }
            for (monday, grade) in book.grades {
                let isUnseen = book.unseenMondays.contains(monday)
                if old.grades[monday] == nil {
                    context.insert(
                        GradeModel(monday: monday.storageValue, grade: grade.rawValue, isUnseen: isUnseen)
                    )
                } else if isUnseen != old.unseenMondays.contains(monday) {
                    try stored(monday)?.isUnseen = isUnseen
                }
            }
        }
    }

    private func stored(_ monday: CalendarDay) throws -> GradeModel? {
        let monday = monday.storageValue
        return try context.fetch(FetchDescriptor<GradeModel>(predicate: #Predicate { $0.monday == monday })).first
    }
}

struct SwiftDataDiaryRepository: DiaryRepository {
    let container: ModelContainer
    private var context: ModelContext { container.mainContext }

    func load() throws -> [Diary] {
        try context.fetch(FetchDescriptor<DiaryModel>(sortBy: [SortDescriptor(\.createdAt)])).compactMap(\.value)
    }

    func save(_ diary: Diary) throws {
        try context.saveOrRollback {
            let model = try stored(on: diary.day).first ?? context.inserted(DiaryModel(day: diary.day.storageValue))
            model.title = diary.title
            model.content = diary.content
        }
    }

    func delete(on day: CalendarDay) throws {
        try context.saveOrRollback {
            try stored(on: day).forEach(context.delete)
        }
    }

    private func stored(on day: CalendarDay) throws -> [DiaryModel] {
        let day = day.storageValue
        return try context.fetch(FetchDescriptor<DiaryModel>(predicate: #Predicate { $0.day == day }))
    }
}

/// 두 목록에서 새로 생겼거나 달라진 값과 사라진 값
private struct Changes<Value: Identifiable & Equatable> {
    let changed: [Value]
    let removedIDs: [Value.ID]

    init(from old: [Value], to new: [Value]) {
        let oldByID = Dictionary(uniqueKeysWithValues: old.map { ($0.id, $0) })
        let newIDs = Set(new.map(\.id))
        changed = new.filter { oldByID[$0.id] != $0 }
        removedIDs = old.map(\.id).filter { !newIDs.contains($0) }
    }
}

private extension ModelContext {
    func inserted<Model: PersistentModel>(_ model: Model) -> Model {
        insert(model)
        return model
    }

    /// 바꾼 것을 한 번에 저장한다. 실패하면 모두 되돌린다.
    func saveOrRollback(_ changes: () throws -> Void) throws {
        do {
            try changes()
            try save()
        } catch {
            rollback()
            throw error
        }
    }
}
