/// 월요일부터 일요일까지 한 주. (R1)
public struct Week: Hashable, Sendable {
    /// 월요일부터 차례로 일곱 날
    public let days: [CalendarDay]

    public var monday: CalendarDay { days[0] }
    public var sunday: CalendarDay { days[6] }

    public init(containing day: CalendarDay) {
        let monday = day.startOfWeek
        days = (0..<7).map { monday.adding(days: $0) }
    }

    public var next: Week { Week(containing: monday.adding(days: 7)) }
    public var previous: Week { Week(containing: monday.adding(days: -7)) }

    /// 그 달에 속하는 주들. 한 주는 그 주 목요일이 있는 달에 속한다. (R12)
    public static func weeks(year: Int, month: Int) -> [Week] {
        guard let firstDay = CalendarDay(year: year, month: month, day: 1) else { return [] }
        return sequence(first: Week(containing: firstDay), next: \.next)
            .prefix(6)
            .filter { $0.thursday.year == year && $0.thursday.month == month }
    }

    private var thursday: CalendarDay { days[3] }
}
