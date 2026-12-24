/// 연과 월. 월간 달력을 그릴 때 쓴다.
public struct Month: Hashable, Sendable {
    public let year: Int
    public let month: Int
    /// 그 달의 날짜가 하루라도 들어 있는 주들. 앞뒤 달의 날짜도 섞여 있다.
    public let weeks: [Week]

    public init(containing day: CalendarDay) {
        let isInMonth = { (other: CalendarDay) in (other.year, other.month) == (day.year, day.month) }
        year = day.year
        month = day.month
        weeks = Array(
            sequence(first: Week(containing: day.adding(days: 1 - day.day)), next: \.next)
                .prefix { $0.days.contains(where: isInMonth) }
        )
    }

    public func contains(_ day: CalendarDay) -> Bool {
        day.year == year && day.month == month
    }

    // 마지막 주 일요일의 다음 날은 언제나 다음 달이고, 첫 주 월요일의 전날은 언제나 이전 달이다.
    public var next: Month { Month(containing: weeks[weeks.count - 1].sunday.adding(days: 1)) }
    public var previous: Month { Month(containing: weeks[0].monday.adding(days: -1)) }
}
