/// 주마다 정해진 등급. 한 번 정하면 바뀌지 않는다. (R10)
public struct GradeBook: Hashable, Sendable {
    /// 그 주 월요일과 등급
    public private(set) var grades: [CalendarDay: WeeklyGrade]

    public init(grades: [CalendarDay: WeeklyGrade] = [:]) {
        self.grades = grades
    }

    public func grade(of week: Week) -> WeeklyGrade? {
        grades[week.monday]
    }

    /// 지금까지 받은 상장. 낮은 것부터 차례로 있다. (R11)
    public var awards: [Award] {
        Award.earned(byGradeCount: grades.values.count { $0 == .su })
    }

    /// 새로 정해져서 사용자에게 보여줄 것
    public struct Settlement: Hashable, Sendable {
        /// 주간 평가 팝업. 바로 지난주 등급이 이번에 정해졌을 때만 있다.
        public let lastWeek: WeeklyResult?
        /// 축하 팝업
        public let newAward: Award?
    }

    /// 끝난 주 가운데 아직 등급이 없는 주를 모두 정한다. 앱을 열 때마다 부른다.
    public mutating func settle(
        _ schedule: Schedule,
        installedOn installedDay: CalendarDay,
        today: CalendarDay
    ) -> Settlement {
        let awardsBefore = awards
        var lastWeek: WeeklyResult?

        var week = Week(containing: installedDay)
        while week.sunday < today {
            if grade(of: week) == nil, let result = schedule.result(of: week, from: installedDay) {
                grades[week.monday] = result.grade
                lastWeek = week.next.days.contains(today) ? result : nil
            }
            week = week.next
        }

        return Settlement(lastWeek: lastWeek, newAward: awards.last { !awardsBefore.contains($0) })
    }
}
