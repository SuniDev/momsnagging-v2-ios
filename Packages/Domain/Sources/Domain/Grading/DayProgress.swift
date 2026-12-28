/// 하루 수행률. 해야 했던 일정이 하나도 없는 날에는 만들어지지 않는다. (R7)
public struct DayProgress: Hashable, Sendable {
    public let completed: Int
    public let required: Int

    public init?(completed: Int, required: Int) {
        guard required > 0 else { return nil }
        self.completed = completed
        self.required = required
    }

    /// 0부터 1까지
    public var rate: Double { Double(completed) / Double(required) }
}

/// 성적표 달력에 보여주는 엄마 표정. (R8)
public enum MomExpression: Hashable, Sendable {
    case smiling
    case neutral
    case angry
    /// 해야 했던 일정이 없는 날
    case unknown
    /// 아직 하나도 하지 않은 오늘. 하루가 끝나지 않아서 못 한 것으로 보지 않는다.
    case undecided

    public init(_ progress: DayProgress?) {
        guard let progress else {
            self = .unknown
            return
        }
        switch progress.completed {
        case 0: self = .angry
        case progress.required: self = .smiling
        default: self = .neutral
        }
    }
}

extension Schedule {
    /// 해야 했던 일정이 없는 날이면 `nil`이다. (R7)
    public func progress(on day: CalendarDay) -> DayProgress? {
        let todosOfDay = todos.filter { $0.day == day && !$0.isPostponed }
        let requirements = habits.compactMap { $0.requirement(on: day) }

        return DayProgress(
            completed: todosOfDay.count { $0.status == .completed } + requirements.count { $0 == .completed },
            required: todosOfDay.count + requirements.count
        )
    }

    /// 성적표 달력에 보여줄 표정. 설치하기 전 날짜는 성적에 넣지 않으므로 물음표다. (R8, R10)
    public func expression(
        on day: CalendarDay, installedOn installedDay: CalendarDay, today: CalendarDay
    ) -> MomExpression {
        let expression = MomExpression(day < installedDay ? nil : progress(on: day))
        return expression == .angry && day == today ? .undecided : expression
    }
}
