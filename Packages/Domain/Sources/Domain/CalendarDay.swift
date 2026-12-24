import Foundation

/// 시각이 없는 날짜. 시간대가 바뀌어도 저장한 날짜가 밀리지 않는다. (R1)
public struct CalendarDay: Hashable, Codable, Sendable {
    public let year: Int
    public let month: Int
    public let day: Int

    /// 달력에 없는 날짜면 `nil`이다.
    public init?(year: Int, month: Int, day: Int) {
        let components = DateComponents(year: year, month: month, day: day)
        guard components.isValidDate(in: Self.calendar) else { return nil }
        self.year = year
        self.month = month
        self.day = day
    }

    /// 어떤 순간이 그 시간대에서 며칠인지 구한다.
    public init(_ date: Date, in timeZone: TimeZone) {
        var calendar = Self.calendar
        calendar.timeZone = timeZone
        self.init(date, calendar: calendar)
    }

    public var weekday: Weekday {
        // 시스템 달력은 일요일이 1, 토요일이 7이다.
        let systemWeekday = Self.calendar.component(.weekday, from: startOfDay)
        return Weekday.allCases[(systemWeekday + 5) % 7]
    }

    /// 이 날짜가 속한 주의 월요일.
    public var startOfWeek: CalendarDay {
        adding(days: 1 - weekday.rawValue)
    }

    public func adding(days: Int) -> CalendarDay {
        // GMT에는 서머타임이 없어 하루가 언제나 24시간이다.
        CalendarDay(startOfDay.addingTimeInterval(Double(days) * Self.secondsPerDay), calendar: Self.calendar)
    }

    /// `other`까지 며칠 남았는지. 지난 날짜면 음수다.
    public func days(until other: CalendarDay) -> Int {
        Int(other.startOfDay.timeIntervalSince(startOfDay) / Self.secondsPerDay)
    }
}

extension CalendarDay: Comparable {
    public static func < (lhs: CalendarDay, rhs: CalendarDay) -> Bool {
        (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }
}

extension CalendarDay {
    private static let secondsPerDay: TimeInterval = 86_400

    /// 날짜끼리의 계산에만 쓴다. 시각이 없으니 어느 시간대로 고정해도 결과가 같다.
    private static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()

    private init(_ date: Date, calendar: Calendar) {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        guard let year = components.year, let month = components.month, let day = components.day else {
            preconditionFailure("그레고리력에는 언제나 연, 월, 일이 있다")
        }
        self.year = year
        self.month = month
        self.day = day
    }

    private var startOfDay: Date {
        guard let date = Self.calendar.date(from: DateComponents(year: year, month: month, day: day)) else {
            preconditionFailure("만들 때 확인한 날짜라 언제나 바꿀 수 있다")
        }
        return date
    }
}
