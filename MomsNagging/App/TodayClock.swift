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
