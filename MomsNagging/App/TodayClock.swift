import Domain
import Foundation
import Observation

/// 화면이 함께 쓰는 오늘 날짜. 앱을 켜 둔 채 자정이 지나면 `refresh`로 새로 정한다. (R1)
@Observable
final class TodayClock {
    private(set) var today: CalendarDay
    private let now: () -> CalendarDay

    init(now: @escaping () -> CalendarDay = { CalendarDay(.now, in: .autoupdatingCurrent) }) {
        self.now = now
        today = now()
    }

    func refresh() {
        let day = now()
        if today != day { today = day }
    }
}

extension CalendarDay? {
    /// 오늘이 바뀐 뒤에도 고른 날짜를 그대로 둘지 정한다. `nil`은 오늘을 보고 있다는 뜻이다.
    ///
    /// 고른 앞날이 오늘이 되거나 지나갔으면 `nil`로 되돌린다. 그대로 두면 그다음 날부터 어제를 보여준다.
    func afterTodayChanged(from old: CalendarDay, to today: CalendarDay) -> CalendarDay? {
        guard let day = self, day <= old || day > today else { return nil }
        return day
    }
}
