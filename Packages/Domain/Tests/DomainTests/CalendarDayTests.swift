import Foundation
import Testing
import Domain

@Suite("R1 날짜")
struct CalendarDayTests {
    @Test("R1 한 주는 월요일에 시작해 일요일에 끝난다")
    func weekStartsOnMonday() throws {
        let thursday = try #require(CalendarDay(year: 2026, month: 12, day: 24))
        let monday = try #require(CalendarDay(year: 2026, month: 12, day: 21))
        let sunday = try #require(CalendarDay(year: 2026, month: 12, day: 27))

        #expect(thursday.weekday == .thursday)
        #expect(thursday.startOfWeek == monday)
        #expect(sunday.startOfWeek == monday)
        #expect(monday.startOfWeek == monday)
        #expect(sunday.adding(days: 1).startOfWeek == sunday.adding(days: 1))
    }

    @Test("R1 같은 순간도 시간대에 따라 날짜가 다르다")
    func dayDependsOnTimeZone() throws {
        let instant = try Date("2026-12-24T15:30:00Z", strategy: .iso8601)
        let seoul = try #require(TimeZone(identifier: "Asia/Seoul"))
        let losAngeles = try #require(TimeZone(identifier: "America/Los_Angeles"))

        #expect(CalendarDay(instant, in: seoul) == CalendarDay(year: 2026, month: 12, day: 25))
        #expect(CalendarDay(instant, in: losAngeles) == CalendarDay(year: 2026, month: 12, day: 24))
    }

    @Test("R1 하루는 자정에 바뀐다")
    func dayChangesAtMidnight() throws {
        let seoul = try #require(TimeZone(identifier: "Asia/Seoul"))
        let beforeMidnight = try Date("2026-12-24T14:59:59Z", strategy: .iso8601)
        let midnight = try Date("2026-12-24T15:00:00Z", strategy: .iso8601)

        #expect(CalendarDay(beforeMidnight, in: seoul) == CalendarDay(year: 2026, month: 12, day: 24))
        #expect(CalendarDay(midnight, in: seoul) == CalendarDay(year: 2026, month: 12, day: 25))
    }

    @Test("R1 저장했다 읽어도 날짜가 같다")
    func survivesEncoding() throws {
        let day = try #require(CalendarDay(year: 2028, month: 2, day: 29))
        let decoded = try JSONDecoder().decode(CalendarDay.self, from: JSONEncoder().encode(day))
        #expect(decoded == day)
    }

    @Test("R1 달력에 없는 날짜는 만들 수 없다", arguments: [
        (2026, 2, 29), (2026, 4, 31), (2026, 13, 1), (2026, 0, 1), (2026, 1, 0)
    ])
    func rejectsInvalidDate(year: Int, month: Int, day: Int) {
        #expect(CalendarDay(year: year, month: month, day: day) == nil)
    }

    @Test("R1 날짜를 더하면 달과 해, 윤일을 넘어간다", arguments: [
        ((2026, 12, 31), 1, (2027, 1, 1)),
        ((2028, 2, 28), 1, (2028, 2, 29)),
        ((2027, 2, 28), 1, (2027, 3, 1)),
        ((2027, 1, 1), -1, (2026, 12, 31)),
        ((2026, 12, 24), 365, (2027, 12, 24))
    ])
    func addsDays(from: (Int, Int, Int), days: Int, to: (Int, Int, Int)) throws {
        let start = try #require(CalendarDay(year: from.0, month: from.1, day: from.2))
        #expect(start.adding(days: days) == CalendarDay(year: to.0, month: to.1, day: to.2))
    }

    @Test("R1 요일은 월요일부터 차례로 돈다")
    func weekdaysInOrder() throws {
        let monday = try #require(CalendarDay(year: 2026, month: 12, day: 21))
        #expect((0..<7).map { monday.adding(days: $0).weekday } == Weekday.allCases)
    }

    @Test("R1 두 날짜 사이의 날 수를 센다")
    func countsDays() throws {
        let friday = try #require(CalendarDay(year: 2027, month: 1, day: 1))
        let previousYear = try #require(CalendarDay(year: 2026, month: 12, day: 30))
        #expect(previousYear.days(until: friday) == 2)
        #expect(friday.days(until: previousYear) == -2)
        #expect(previousYear < friday)
    }
}
