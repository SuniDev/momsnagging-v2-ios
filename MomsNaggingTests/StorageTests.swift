import Domain
import Foundation
import SwiftData
import Testing
@testable import MomsNagging

/// 테스트마다 새 파일에 저장하고, 다시 열어서 남아 있는지 본다.
private struct TemporaryStorage {
    private let url = FileManager.default.temporaryDirectory
        .appending(path: "MomsNaggingTests-\(UUID().uuidString)", directoryHint: .isDirectory)

    init() throws {
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    }

    /// 앱을 껐다 켠 것처럼 저장 파일을 새로 연다.
    func open() throws -> ModelContainer {
        try .momsNagging(at: url.appending(path: "test.store"))
    }

    func remove() {
        try? FileManager.default.removeItem(at: url)
    }
}

private extension Schedule {
    /// 배열에 담긴 순서는 상관없다. 목록 순서는 일정마다 가진 자리 번호로 정한다.
    var contents: Set<AnyHashable> {
        Set(todos.map(AnyHashable.init) + habits.map(AnyHashable.init))
    }
}

private let christmas = CalendarDay(year: 2026, month: 12, day: 25)!
private let details = ScheduleDetails(title: "물 마시기", timing: "아무때나", reminder: TimeOfDay(hour: 9, minute: 5))

@Suite("프로필 저장")
struct ProfileRepositoryTests {
    @Test("호칭 설정을 끝내지 않았으면 프로필이 없다")
    func empty() throws {
        let storage = try TemporaryStorage()
        defer { storage.remove() }
        #expect(try SwiftDataProfileRepository(container: storage.open()).load() == nil)
    }

    @Test("앱을 껐다 켜도 호칭과 각오, 성격, 알림 설정이 남는다", arguments: [
        Nickname.son, .daughter, Nickname(custom: "우리 강아지")!
    ], MomPersonality.allCases)
    func survivesRelaunch(nickname: Nickname, personality: MomPersonality) throws {
        let storage = try TemporaryStorage()
        defer { storage.remove() }
        let profile = UserProfile(
            installedDay: christmas, nickname: nickname, resolution: "일찍 자자", personality: personality,
            naggingSettings: NaggingSettings(todos: false, weeklyReport: false)
        )

        try SwiftDataProfileRepository(container: storage.open()).save(profile)
        #expect(try SwiftDataProfileRepository(container: storage.open()).load() == profile)
    }

    @Test("여러 번 저장해도 프로필은 하나다")
    func onlyOneProfile() throws {
        let storage = try TemporaryStorage()
        defer { storage.remove() }
        var profile = UserProfile(installedDay: christmas, nickname: .daughter)
        try SwiftDataProfileRepository(container: storage.open()).save(profile)
        profile.nickname = .son
        try SwiftDataProfileRepository(container: storage.open()).save(profile)

        let container = try storage.open()
        #expect(try container.mainContext.fetchCount(FetchDescriptor<ProfileModel>()) == 1)
        #expect(try SwiftDataProfileRepository(container: container).load() == profile)
    }

    @Test("읽을 수 없는 프로필이면 처음부터 시작하지 않고 오류를 낸다")
    func unreadable() throws {
        let storage = try TemporaryStorage()
        defer { storage.remove() }
        let container = try storage.open()
        container.mainContext.insert(ProfileModel())
        #expect(throws: StorageError.unreadableProfile) {
            try SwiftDataProfileRepository(container: container).load()
        }
    }
}

@Suite("일정 저장")
struct ScheduleRepositoryTests {
    @Test("앱을 껐다 켜도 할 일과 습관, 지난 기록이 남는다")
    func survivesRelaunch() throws {
        let storage = try TemporaryStorage()
        defer { storage.remove() }

        var habit = Habit(startDay: christmas, details: details, recurrence: .timesPerWeek(3))
        habit.setCompleted(true, on: christmas)
        habit.skip(on: christmas.adding(days: 3), today: christmas.adding(days: 3))
        habit.edit(
            from: christmas.adding(days: 7),
            details: ScheduleDetails(title: "물 두 잔", timing: "오후", reminder: nil),
            recurrence: .weekdays([.monday, .sunday])
        )
        habit.delete(from: christmas.adding(days: 30))

        let postponed = Todo(day: christmas, details: details)
        var schedule = Schedule(
            todos: [postponed, Todo(day: christmas, details: details, status: .completed)],
            habits: [habit, Habit(startDay: christmas, details: details, recurrence: .weekdays([.friday]))]
        )
        let nextID = schedule.postponeTodo(postponed.id)
        #expect(nextID != nil)

        try SwiftDataScheduleRepository(container: storage.open()).save(schedule, replacing: Schedule())
        #expect(try SwiftDataScheduleRepository(container: storage.open()).load().contents == schedule.contents)
    }

    @Test("바꾸고 지운 것도 그대로 저장된다")
    func savesChanges() throws {
        let storage = try TemporaryStorage()
        defer { storage.remove() }
        let todo = Todo(day: christmas, details: details)
        var habit = Habit(startDay: christmas, details: details, recurrence: .timesPerWeek(2))
        habit.setCompleted(true, on: christmas)
        var habitToRemove = Habit(startDay: christmas, details: details, recurrence: .timesPerWeek(1))
        habitToRemove.setCompleted(true, on: christmas)
        let original = Schedule(todos: [todo], habits: [habit, habitToRemove])
        try SwiftDataScheduleRepository(container: storage.open()).save(original, replacing: Schedule())

        var changed = original
        let nextID = changed.postponeTodo(todo.id)
        #expect(nextID != nil)
        changed.updateHabit(habit.id) {
            $0.setCompleted(false, on: christmas)
            $0.setCompleted(true, on: christmas.adding(days: 1))
            return $0.edit(from: christmas.adding(days: 2), details: details, recurrence: .timesPerWeek(5))
        }
        changed.delete(habitToRemove.id, from: christmas)
        #expect(changed.habits.count == 1)
        try SwiftDataScheduleRepository(container: storage.open()).save(changed, replacing: original)
        #expect(try SwiftDataScheduleRepository(container: storage.open()).load().contents == changed.contents)

        var canceled = changed
        canceled.cancelPostponement(of: todo.id)
        try SwiftDataScheduleRepository(container: storage.open()).save(canceled, replacing: changed)

        let container = try storage.open()
        #expect(try SwiftDataScheduleRepository(container: container).load().contents == canceled.contents)
        #expect(try container.mainContext.fetchCount(FetchDescriptor<TodoModel>()) == 1)
        // 지운 습관의 계획과 기록이 남아 있지 않다.
        #expect(try container.mainContext.fetchCount(FetchDescriptor<HabitPlanModel>()) == canceled.habits[0].plans.count)
        #expect(try container.mainContext.fetchCount(FetchDescriptor<HabitRecordModel>()) == canceled.habits[0].records.count)
    }

    @Test("R6 바꾼 순서가 앱을 껐다 켜도 남고, 새 일정은 맨 아래에 붙는다")
    func savesOrder() throws {
        let storage = try TemporaryStorage()
        defer { storage.remove() }
        var schedule = Schedule()
        schedule.add(Todo(day: christmas, details: details))
        schedule.add(Habit(startDay: christmas, details: details, recurrence: .timesPerWeek(3)))
        schedule.add(Todo(day: christmas, details: details))
        try SwiftDataScheduleRepository(container: storage.open()).save(schedule, replacing: Schedule())

        var reordered = schedule
        // 맨 아래를 맨 위로 올려, 할 일과 습관의 자리가 모두 바뀌게 한다.
        var ids = schedule.items(on: christmas).map(\.id)
        ids.insert(ids.removeLast(), at: 0)
        reordered.reorder(ids)
        try SwiftDataScheduleRepository(container: storage.open()).save(reordered, replacing: schedule)

        var loaded = try SwiftDataScheduleRepository(container: storage.open()).load()
        #expect(loaded.items(on: christmas).map(\.id) == ids)

        let new = Todo(day: christmas, details: details)
        loaded.add(new)
        #expect(loaded.items(on: christmas).map(\.id) == ids + [new.id])
    }

    @Test("읽을 수 없는 일정은 건너뛰고 나머지는 읽는다")
    func skipsUnreadable() throws {
        let storage = try TemporaryStorage()
        defer { storage.remove() }
        let container = try storage.open()
        let todo = Todo(day: christmas, details: details)
        let repository = SwiftDataScheduleRepository(container: container)
        try repository.save(Schedule(todos: [todo]), replacing: Schedule())
        container.mainContext.insert(TodoModel(id: UUID()))
        container.mainContext.insert(HabitModel(id: UUID()))

        #expect(try repository.load() == Schedule(todos: [todo]))
    }
}

@Suite("호칭과 성격 바꾸기")
struct ProfileStoreTests {
    private final class FakeRepository: ProfileRepository {
        struct SaveError: Error {}
        var stored: UserProfile?
        var failsToSave = false

        func load() -> UserProfile? { stored }

        func save(_ profile: UserProfile) throws {
            if failsToSave { throw SaveError() }
            stored = profile
        }
    }

    @Test("호칭 설정을 끝내면 다정한 엄마로 시작한다")
    func start() throws {
        let repository = FakeRepository()
        let store = try ProfileStore(repository: repository)
        #expect(store.profile == nil)

        store.start(nickname: .daughter, today: christmas)
        #expect(store.profile == UserProfile(installedDay: christmas, nickname: .daughter, personality: .warm))
        #expect(repository.stored == store.profile)
    }

    @Test("성격을 바꾸면 바로 저장된다")
    func changePersonality() throws {
        let repository = FakeRepository()
        let store = try ProfileStore(repository: repository)
        store.start(nickname: .son, today: christmas)
        store.update { $0.personality = .angry }
        #expect(store.profile?.personality == .angry)
        #expect(repository.stored?.personality == .angry)
    }

    @Test("저장에 실패하면 화면의 값도 바꾸지 않고 알려준다")
    func saveFailure() throws {
        let repository = FakeRepository()
        let store = try ProfileStore(repository: repository)
        store.start(nickname: .son, today: christmas)
        repository.failsToSave = true

        store.update { $0.personality = .cool }
        #expect(store.profile?.personality == .warm)
        #expect(store.isSaveErrorPresented)
    }
}

@Suite("성적과 일기 저장")
struct RecordRepositoryTests {
    @Test("R10 정해진 등급은 앱을 껐다 켜도 남고, 나중 등급만 더한다")
    func grades() throws {
        let storage = try TemporaryStorage()
        defer { storage.remove() }
        let monday = christmas.startOfWeek
        let first = GradeBook(grades: [monday: .su])
        let second = GradeBook(
            grades: [monday: .su, monday.adding(days: 7): .ga], unseenMondays: [monday.adding(days: 7)]
        )
        try SwiftDataGradeRepository(container: storage.open()).save(first, replacing: GradeBook())
        try SwiftDataGradeRepository(container: storage.open()).save(second, replacing: first)

        let container = try storage.open()
        #expect(try SwiftDataGradeRepository(container: container).load() == second)
        #expect(try container.mainContext.fetchCount(FetchDescriptor<GradeModel>()) == 2)

        var seen = second
        seen.markNewsSeen()
        try SwiftDataGradeRepository(container: container).save(seen, replacing: second)
        #expect(try SwiftDataGradeRepository(container: storage.open()).load() == seen)
    }

    @Test("R10 등급 없음으로 정한 주도 앱을 껐다 켜면 그대로 남고, 되돌리면 지워진다")
    func ungradedWeeks() throws {
        let storage = try TemporaryStorage()
        defer { storage.remove() }
        let monday = christmas.startOfWeek
        let first = GradeBook(grades: [monday: .su], ungradedMondays: [monday.adding(days: 7), monday.adding(days: 14)])
        let second = GradeBook(grades: [monday: .su, monday.adding(days: 7): .mi], ungradedMondays: [monday.adding(days: 14)])
        try SwiftDataGradeRepository(container: storage.open()).save(first, replacing: GradeBook())
        #expect(try SwiftDataGradeRepository(container: storage.open()).load() == first)

        let container = try storage.open()
        try SwiftDataGradeRepository(container: container).save(second, replacing: first)
        #expect(try SwiftDataGradeRepository(container: storage.open()).load() == second)
        #expect(try container.mainContext.fetchCount(FetchDescriptor<GradeModel>()) == 3)
    }

    @Test("R10 버린 등급은 앱을 껐다 켜도 돌아오지 않는다")
    func droppedGrades() throws {
        let storage = try TemporaryStorage()
        defer { storage.remove() }
        let monday = christmas.startOfWeek
        let future = monday.adding(days: 7)
        let first = GradeBook(grades: [monday: .su, future: .ga], unseenMondays: [future])
        let second = GradeBook(grades: [monday: .su])
        try SwiftDataGradeRepository(container: storage.open()).save(first, replacing: GradeBook())
        try SwiftDataGradeRepository(container: storage.open()).save(second, replacing: first)
        #expect(try SwiftDataGradeRepository(container: storage.open()).load() == second)
    }

    @Test("일기는 하루에 하나만 남고, 고치거나 지운 대로 남는다")
    func diaries() throws {
        let storage = try TemporaryStorage()
        defer { storage.remove() }
        let today = Diary(day: christmas, title: "크리스마스", content: "첫 줄\n둘째 줄")
        let tomorrow = Diary(day: christmas.adding(days: 1), title: "토요일", content: "쉬는 날")
        let edited = Diary(day: christmas, title: "크리스마스", content: "고친 일기")

        let first = try SwiftDataDiaryRepository(container: storage.open())
        try first.save(today)
        try first.save(tomorrow)
        #expect(try Set(SwiftDataDiaryRepository(container: storage.open()).load()) == [today, tomorrow])

        try SwiftDataDiaryRepository(container: storage.open()).save(edited)
        try SwiftDataDiaryRepository(container: storage.open()).delete(on: tomorrow.day)
        #expect(try SwiftDataDiaryRepository(container: storage.open()).load() == [edited])
    }
}

@Suite("저장된 기록 열기")
struct StoreLoaderTests {
    private struct LockedError: Error {}

    @Test("처음에 열지 못해도, 열 수 있게 되면 앱을 껐다 켜지 않아도 남은 기록이 보인다")
    func opensLater() throws {
        let storage = try TemporaryStorage()
        defer { storage.remove() }
        let profile = UserProfile(installedDay: christmas, nickname: .daughter)
        try SwiftDataProfileRepository(container: storage.open()).save(profile)

        var isLocked = true
        let loader = StoreLoader {
            if isLocked { throw LockedError() }
            return try storage.open()
        }
        #expect(loader.stores == nil)
        #expect(loader.loadIfNeeded() == nil)

        isLocked = false
        #expect(loader.loadIfNeeded()?.profile.profile == profile)
        #expect(loader.stores?.profile.profile == profile)
    }

    @Test("한 번 열었으면 다시 열지 않는다")
    func opensOnce() throws {
        let storage = try TemporaryStorage()
        defer { storage.remove() }
        var openCount = 0
        let loader = StoreLoader {
            openCount += 1
            return try storage.open()
        }
        let first = try #require(loader.stores)
        #expect(loader.loadIfNeeded()?.schedule === first.schedule)
        #expect(openCount == 1)
    }
}

@Suite("데이터 초기화")
struct EraseTests {
    @Test("저장한 것을 모두 지우고, 앱을 껐다 켜도 처음부터 시작한다")
    func eraseAll() throws {
        let storage = try TemporaryStorage()
        defer { storage.remove() }
        let container = try storage.open()
        let profiles = try ProfileStore(repository: SwiftDataProfileRepository(container: container))
        let schedules = try ScheduleStore(repository: SwiftDataScheduleRepository(container: container))
        let diaries = try DiaryStore(repository: SwiftDataDiaryRepository(container: container))
        let grades = SwiftDataGradeRepository(container: container)

        profiles.start(nickname: .daughter, today: christmas)
        var habit = Habit(startDay: christmas, details: details, recurrence: .timesPerWeek(3))
        habit.setCompleted(true, on: christmas)
        schedules.update {
            $0.add(Todo(day: christmas, details: details))
            $0.add(habit)
            return true
        }
        #expect(diaries.save(Diary(day: christmas, title: "크리스마스", content: "눈이 왔다")))
        try grades.save(GradeBook(grades: [christmas.startOfWeek: .su]), replacing: GradeBook())

        try container.mainContext.eraseAll()
        try profiles.reload()
        try schedules.reload()
        try diaries.reload()
        #expect(profiles.profile == nil)
        #expect(schedules.schedule == Schedule())
        #expect(diaries.diaries.isEmpty)

        let reopenedContainer = try storage.open()
        let reopened = reopenedContainer.mainContext
        #expect(try reopened.fetchCount(FetchDescriptor<ProfileModel>()) == 0)
        #expect(try reopened.fetchCount(FetchDescriptor<TodoModel>()) == 0)
        #expect(try reopened.fetchCount(FetchDescriptor<HabitModel>()) == 0)
        #expect(try reopened.fetchCount(FetchDescriptor<HabitPlanModel>()) == 0)
        #expect(try reopened.fetchCount(FetchDescriptor<HabitRecordModel>()) == 0)
        #expect(try reopened.fetchCount(FetchDescriptor<GradeModel>()) == 0)
        #expect(try reopened.fetchCount(FetchDescriptor<DiaryModel>()) == 0)
    }
}
