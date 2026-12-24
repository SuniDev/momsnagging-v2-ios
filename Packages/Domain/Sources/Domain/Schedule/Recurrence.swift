/// 습관의 이행 주기. (R2)
public enum Recurrence: Hashable, Codable, Sendable {
    /// 요일 습관: 고른 요일마다
    case weekdays(Set<Weekday>)
    /// N회 습관: 일주일에 N번 이상
    case timesPerWeek(Int)

    /// 고를 수 있는 횟수
    public static let timesPerWeekRange = 1...6

    /// 요일은 1~7개, 횟수는 1~6번만 고를 수 있다.
    public var isValid: Bool {
        switch self {
        case .weekdays(let weekdays): !weekdays.isEmpty
        case .timesPerWeek(let count): Self.timesPerWeekRange.contains(count)
        }
    }
}
