/// 주마다 정해진 등급. 한 번 정하면 바뀌지 않는다. (R10)
public struct GradeBook: Hashable, Sendable {
    /// 그 주 월요일과 등급
    public private(set) var grades: [CalendarDay: WeeklyGrade]

    /// 등급을 정했지만 아직 보여주지 않은 주의 월요일
    public private(set) var unseenMondays: Set<CalendarDay>

    public init(grades: [CalendarDay: WeeklyGrade] = [:], unseenMondays: Set<CalendarDay> = []) {
        self.grades = grades
        self.unseenMondays = unseenMondays
    }

    public func grade(of week: Week) -> WeeklyGrade? {
        grades[week.monday]
    }

    /// 지금까지 받은 상장. 낮은 것부터 차례로 있다. (R11)
    public var awards: [Award] {
        Award.earned(byGradeCount: grades.values.count { $0 == .su })
    }

    /// 새로 정해져서 사용자에게 보여줄 것
    public struct News: Hashable, Sendable {
        /// 주간 평가 팝업. 바로 지난주 것만 보여준다.
        public let lastWeek: WeeklyGrade?
        /// 축하 팝업
        public let newAward: Award?
    }

    /// 아직 보여주지 않은 것. 보여준 뒤 `markNewsSeen()`을 부를 때까지 남아 있다.
    public func news(on today: CalendarDay) -> News {
        let lastMonday = Week(containing: today).monday.adding(days: -7)
        let seenAwards = Award.earned(
            byGradeCount: grades.count { $0.value == .su && !unseenMondays.contains($0.key) }
        )
        return News(
            lastWeek: unseenMondays.contains(lastMonday) ? grades[lastMonday] : nil,
            newAward: awards.last { !seenAwards.contains($0) }
        )
    }

    public mutating func markNewsSeen() {
        unseenMondays = []
    }

    /// 끝난 주 가운데 아직 등급이 없는 주를 모두 정한다. 앱을 열 때마다 부른다.
    public mutating func settle(
        _ schedule: Schedule,
        installedOn installedDay: CalendarDay,
        today: CalendarDay
    ) {
        var week = Week(containing: installedDay)
        while week.sunday < today {
            if grade(of: week) == nil, let result = schedule.result(of: week, from: installedDay) {
                grades[week.monday] = result.grade
                unseenMondays.insert(week.monday)
            }
            week = week.next
        }
    }
}
