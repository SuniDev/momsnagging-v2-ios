import Testing
@testable import Domain

@Suite("월간 달력")
struct MonthTests {
    private func month(_ year: Int, _ month: Int) throws -> Month {
        Month(containing: try #require(CalendarDay(year: year, month: month, day: 1)))
    }

    @Test("R1 한 달을 월요일에 시작하는 주로 나눈다", arguments: [
        // 연, 월, 주 수, 첫 주에서 1일의 자리(월요일이 0)
        (2026, 12, 5, 1), (2027, 2, 4, 0), (2026, 8, 6, 5), (2026, 11, 6, 6), (2028, 2, 5, 1)
    ])
    func weeks(year: Int, number: Int, weekCount: Int, firstDayIndex: Int) throws {
        let month = try month(year, number)
        #expect(month.weeks.count == weekCount)
        #expect(month.weeks.first?.days.firstIndex { month.contains($0) } == firstDayIndex)
    }

    @Test("R1 그 달의 모든 날짜가 빠짐없이 한 번씩 나온다")
    func everyDayOnce() throws {
        var month = try month(2026, 1)
        for lastDay in [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31] {
            #expect(month.weeks.flatMap(\.days).filter(month.contains).map(\.day) == Array(1...lastDay))
            month = month.next
        }
        #expect(month == (try self.month(2027, 1)))
    }

    @Test("R1 이전 달과 다음 달은 해를 넘어간다")
    func neighbors() throws {
        #expect(try month(2026, 12).next == month(2027, 1))
        #expect(try month(2027, 1).previous == month(2026, 12))
        #expect(try month(2026, 6).next.previous == month(2026, 6))
        #expect(Month(containing: thisWeek.sunday) == (try month(2026, 12)))
    }
}
