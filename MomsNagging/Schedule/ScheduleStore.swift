import Domain
import Observation

/// 화면이 함께 쓰는 할 일과 습관
@Observable
final class ScheduleStore {
    private(set) var schedule: Schedule
    var isSaveErrorPresented = false

    private let repository: any ScheduleRepository

    init(repository: any ScheduleRepository) throws {
        self.repository = repository
        schedule = try repository.load()
    }

    /// 저장된 것이 밖에서 바뀌었을 때 다시 읽는다.
    func reload() throws {
        schedule = try repository.load()
    }

    /// 바꾸고 바로 저장한다. 바꿀 것이 없거나 저장하지 못하면 그대로 두고 `false`를 돌려준다.
    @discardableResult
    func update(_ change: (inout Schedule) -> Bool) -> Bool {
        do {
            return try updateOrThrow(change)
        } catch {
            isSaveErrorPresented = true
            return false
        }
    }

    /// `update`와 같지만, 저장하지 못하면 화면에 알리지 않고 오류를 던진다. 화면 밖에서 바꿀 때 쓴다.
    func updateOrThrow(_ change: (inout Schedule) throws -> Bool) throws -> Bool {
        var changed = schedule
        guard try change(&changed) else { return false }
        try repository.save(changed, replacing: schedule)
        schedule = changed
        return true
    }
}
