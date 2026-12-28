import Domain
import Foundation

/// 화면을 거치지 않고 일정 하나를 완료하거나 미루거나 건너뛴다. (R17)
final class ScheduleActionPerformer {
    private let schedule: ScheduleStore
    private let naggingKeeper: NaggingKeeper
    private let now: () -> Date

    init(schedule: ScheduleStore, naggingKeeper: NaggingKeeper, now: @escaping () -> Date = { .now }) {
        self.schedule = schedule
        self.naggingKeeper = naggingKeeper
        self.now = now
    }

    /// 저장하고, 예약한 알림을 다시 맞춘 뒤에 끝난다. 이미 그렇게 되어 있으면 그대로 둔다.
    ///
    /// 할 수 없으면 `ScheduleActionRefusal`을, 저장하지 못하면 저장소의 오류를 던지고 아무것도 바꾸지 않는다.
    func perform(_ action: ScheduleAction, _ id: ScheduleItem.ID, on day: CalendarDay) async throws {
        let today = CalendarDay(now(), in: .autoupdatingCurrent)
        let isChanged = try schedule.updateOrThrow { try $0.perform(action, id, on: day, today: today) }
        if isChanged { await naggingKeeper.refreshAndWait() }
    }
}
