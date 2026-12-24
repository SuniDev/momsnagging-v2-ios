/// 주간 평가 등급. (R9)
public enum WeeklyGrade: String, CaseIterable, Codable, Sendable {
    /// 수
    case su
    /// 우
    case woo
    /// 미
    case mi
    /// 양
    case yang
    /// 가
    case ga

    /// - Parameter average: 소수 첫째 자리까지 반올림한 평균(%)
    init(average: Double) {
        switch average {
        case 90...: self = .su
        case 70...: self = .woo
        case 50...: self = .mi
        case 30...: self = .yang
        default: self = .ga
        }
    }
}

/// 한 주의 평균과 등급. 수행률이 있는 날이 하루도 없으면 만들어지지 않는다. (R9)
public struct WeeklyResult: Hashable, Sendable {
    /// 소수 첫째 자리까지의 퍼센트
    public let average: Double
    public let grade: WeeklyGrade

    init?(_ days: [DayProgress?]) {
        let rates = days.compactMap { $0?.rate }
        guard !rates.isEmpty else { return nil }
        average = (rates.reduce(0, +) / Double(rates.count) * 1_000).rounded() / 10
        grade = WeeklyGrade(average: average)
    }
}

extension Schedule {
    /// - Parameter firstDay: 이 날짜부터 센다. 설치한 주에만 의미가 있다. (R10)
    public func result(of week: Week, from firstDay: CalendarDay? = nil) -> WeeklyResult? {
        let days = week.days.filter { $0 >= firstDay ?? week.monday }
        return WeeklyResult(days.map(progress))
    }
}
