import Domain
import Testing
@testable import MomsNagging

@Suite("오늘이 바뀔 때")
struct TodayClockTests {
    private let christmas = CalendarDay(year: 2026, month: 12, day: 25)!

    /// 25일에 고른 날짜가 `days`일 뒤에도 남아 있는지
    private func picked(_ offset: Int, after days: Int) -> CalendarDay? {
        CalendarDay?.some(christmas.adding(days: offset))
            .afterTodayChanged(from: christmas, to: christmas.adding(days: days))
    }

    @Test("R1 자정이 지나면 오늘이 바뀐다")
    func refresh() {
        var day = christmas
        let clock = TodayClock { day }
        day = christmas.adding(days: 1)
        #expect(clock.today == christmas)
        clock.refresh()
        #expect(clock.today == day)
    }

    @Test("R1 골라 둔 앞날이 오늘이 되거나 지나가면 오늘을 보여준다")
    func pickedDayComes() {
        #expect(picked(1, after: 1) == nil)
        #expect(picked(1, after: 3) == nil)
    }

    @Test("R1 지난 날이나 아직 오지 않은 날을 골랐으면 그대로 보여준다")
    func pickedDayStays() {
        #expect(picked(-2, after: 1) == christmas.adding(days: -2))
        #expect(picked(5, after: 1) == christmas.adding(days: 5))
        #expect(CalendarDay?.none.afterTodayChanged(from: christmas, to: christmas.adding(days: 1)) == nil)
    }
}
