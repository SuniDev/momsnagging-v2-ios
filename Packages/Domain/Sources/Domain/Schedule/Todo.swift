import Foundation

/// 정한 하루에만 보이는 할 일. (R2)
public struct Todo: Identifiable, Hashable, Sendable {
    public enum Status: Hashable, Sendable {
        case pending
        case completed
        /// 다음 날로 미뤘다. `next`는 다음 날 생긴 할 일이다.
        case postponed(next: Todo.ID)
    }

    public let id: UUID
    public internal(set) var day: CalendarDay
    public internal(set) var details: ScheduleDetails
    public internal(set) var status: Status
    /// 목록에서의 자리. 작을수록 위에 있다. `Schedule`에 추가할 때 정해진다. (R6)
    public internal(set) var position: Int

    public init(
        id: UUID = UUID(),
        day: CalendarDay,
        details: ScheduleDetails,
        status: Status = .pending,
        position: Int = 0
    ) {
        self.id = id
        self.day = day
        self.details = details
        self.status = status
        self.position = position
    }

    public var isPostponed: Bool {
        if case .postponed = status { true } else { false }
    }
}
