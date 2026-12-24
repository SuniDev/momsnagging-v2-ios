import Foundation

/// 끝나는 날 없이 반복하는 습관. (R2)
///
/// 수정하면 새 `Plan`이 붙는다. 앞의 `Plan`과 기록은 그대로 남아 지난 날짜의 이름과 성적이 바뀌지 않는다. (R6)
public struct Habit: Identifiable, Hashable, Sendable {
    /// 어느 날짜부터 쓰는 내용과 주기
    public struct Plan: Hashable, Sendable {
        public let startDay: CalendarDay
        public let details: ScheduleDetails
        public let recurrence: Recurrence

        public init(startDay: CalendarDay, details: ScheduleDetails, recurrence: Recurrence) {
            self.startDay = startDay
            self.details = details
            self.recurrence = recurrence
        }
    }

    public enum Status: Hashable, Sendable {
        case pending
        case completed
        /// N회 습관만 건너뛸 수 있다.
        case skipped
    }

    public enum Record: Hashable, Sendable {
        case completed
        case skipped
    }

    public let id: UUID
    /// 시작 날짜 순서. 언제나 하나 이상 있다.
    public private(set) var plans: [Plan]
    /// 이 날짜부터 보이지 않는다.
    public private(set) var deletedFrom: CalendarDay?
    public private(set) var records: [CalendarDay: Record] = [:]
    /// 목록에서의 자리. 작을수록 위에 있다. `Schedule`에 추가할 때 정해진다. (R6)
    public internal(set) var position = 0

    public init(id: UUID = UUID(), startDay: CalendarDay, details: ScheduleDetails, recurrence: Recurrence) {
        self.id = id
        plans = [Plan(startDay: startDay, details: details, recurrence: recurrence)]
    }

    /// 저장해 둔 습관을 되살린다. 계획이 하나도 없으면 `nil`이다.
    public init?(
        id: UUID,
        plans: [Plan],
        deletedFrom: CalendarDay?,
        records: [CalendarDay: Record],
        position: Int = 0
    ) {
        guard !plans.isEmpty else { return nil }
        self.id = id
        self.plans = plans.sorted { $0.startDay < $1.startDay }
        self.deletedFrom = deletedFrom
        self.records = records
        self.position = position
    }

    public var startDay: CalendarDay { plans[0].startDay }
}

// MARK: - 날짜마다 보이는 것 (R2, R3)

extension Habit {
    public func isScheduled(on day: CalendarDay) -> Bool {
        visiblePlan(on: day) != nil
    }

    public func details(on day: CalendarDay) -> ScheduleDetails? {
        visiblePlan(on: day)?.details
    }

    public func recurrence(on day: CalendarDay) -> Recurrence? {
        visiblePlan(on: day)?.recurrence
    }

    /// 그날 보이지 않으면 `nil`이다.
    public func status(on day: CalendarDay) -> Status? {
        guard let plan = visiblePlan(on: day) else { return nil }
        switch (records[day], plan.recurrence) {
        case (.completed, _): return .completed
        case (.skipped, .timesPerWeek): return .skipped
        case (.skipped, .weekdays), (nil, _): return .pending
        }
    }

    private func visiblePlan(on day: CalendarDay) -> Plan? {
        if let deletedFrom, day >= deletedFrom { return nil }
        guard let plan = plan(on: day) else { return nil }
        switch plan.recurrence {
        case .weekdays(let weekdays): return weekdays.contains(day.weekday) ? plan : nil
        case .timesPerWeek: return plan
        }
    }

    /// 그날 쓰는 계획. 삭제했는지는 보지 않는다.
    private func plan(on day: CalendarDay) -> Plan? {
        plans.last { $0.startDay <= day }
    }
}

// MARK: - 완료와 건너뜀 (R3, R5)

extension Habit {
    /// 체크박스를 바꾼다. 건너뛴 날이나 보이지 않는 날이면 바꾸지 않고 `false`를 돌려준다.
    @discardableResult
    public mutating func setCompleted(_ isCompleted: Bool, on day: CalendarDay) -> Bool {
        switch status(on: day) {
        case .pending, .completed:
            records[day] = isCompleted ? .completed : nil
            return true
        case .skipped, nil:
            return false
        }
    }

    /// 이번 주에 앞으로 더 건너뛸 수 있는 횟수. 요일 습관은 언제나 0이다. (R5)
    public func remainingSkips(on day: CalendarDay, today: CalendarDay) -> Int {
        guard let goal = countingWeek(on: day) else { return 0 }
        let firstDay = min(day, today)
        let undecidedDays = goal.days.count { $0 >= firstDay && !isCompleted(on: $0) && !isSkipped(on: $0) }
        let remainingGoal = max(0, goal.count - goal.days.count(where: isCompleted))
        return max(0, undecidedDays - remainingGoal)
    }

    /// 더 건너뛸 수 없거나 `안 함`이 아니면 바꾸지 않고 `false`를 돌려준다.
    @discardableResult
    public mutating func skip(on day: CalendarDay, today: CalendarDay) -> Bool {
        guard status(on: day) == .pending, remainingSkips(on: day, today: today) > 0 else { return false }
        records[day] = .skipped
        return true
    }

    @discardableResult
    public mutating func cancelSkip(on day: CalendarDay) -> Bool {
        guard status(on: day) == .skipped else { return false }
        records[day] = nil
        return true
    }
}

// MARK: - 수정과 삭제 (R6)

extension Habit {
    /// 보고 있던 날짜부터 내용과 주기를 바꾼다.
    @discardableResult
    public mutating func edit(
        from day: CalendarDay,
        details: ScheduleDetails,
        recurrence: Recurrence
    ) -> Bool {
        guard isScheduled(on: day), recurrence.isValid else { return false }
        plans.removeAll { $0.startDay >= day }
        plans.append(Plan(startDay: day, details: details, recurrence: recurrence))
        return true
    }

    /// 아직 시작하지 않은 습관의 시작 날짜를 바꾼다.
    @discardableResult
    public mutating func changeStartDay(to newStartDay: CalendarDay, today: CalendarDay) -> Bool {
        guard startDay > today else { return false }
        let firstPlan = plan(on: newStartDay) ?? plans[0]
        let laterPlans = plans.filter { $0.startDay > newStartDay && $0 != firstPlan }
        plans = [Plan(startDay: newStartDay, details: firstPlan.details, recurrence: firstPlan.recurrence)]
            + laterPlans
        // 삭제한 날짜 뒤로 옮기면 하루도 보이지 않게 되므로 삭제를 되돌린다.
        if let deletedFrom, deletedFrom <= newStartDay { self.deletedFrom = nil }
        return true
    }

    /// 보고 있던 날짜부터 보이지 않게 한다. 그 전 기록은 남는다.
    public mutating func delete(from day: CalendarDay) {
        deletedFrom = min(day, deletedFrom ?? day)
    }
}

// MARK: - 성적에 들어가는지 (R7)

extension Habit {
    enum Requirement {
        case completed
        case missed
    }

    /// 그날 해야 했던 일정이면 했는지 못 했는지, 아니면 `nil`.
    func requirement(on day: CalendarDay) -> Requirement? {
        switch status(on: day) {
        case .completed: .completed
        case .pending: isRequired(on: day) ? .missed : nil
        case .skipped, nil: nil
        }
    }

    /// N회 습관은 그날 안 하면 목표를 못 채우는 날에만 해야 한다.
    private func isRequired(on day: CalendarDay) -> Bool {
        guard let goal = countingWeek(on: day) else { return true }
        let completedBefore = goal.days.count { $0 < day && isCompleted(on: $0) }
        let availableDays = goal.days.count { $0 >= day && !isSkipped(on: $0) }
        return goal.count - completedBefore >= availableDays
    }
}

// MARK: - N회 습관의 한 주 목표

extension Habit {
    /// 그날이 속한 주의 목표 횟수. 요일 습관이면 `nil`이다. (R2, R6)
    public func weeklyGoal(on day: CalendarDay) -> Int? {
        countingWeek(on: day)?.count
    }

    /// 그날이 속한 주의 목표를 이미 채웠는지. 요일 습관은 언제나 `false`다. (R15)
    public func hasMetWeeklyGoal(on day: CalendarDay) -> Bool {
        guard let goal = countingWeek(on: day) else { return false }
        return goal.days.count(where: isCompleted) >= goal.count
    }

    /// 목표 횟수와, 그 목표로 세는 날들
    private struct CountingWeek {
        let count: Int
        let days: [CalendarDay]
    }

    /// 그 주에 이어지는 N회 계획을 하나로 본다. 목표는 마지막에 바꾼 값을 쓴다.
    /// 주 중간에 시작했으면 시작한 날부터 센다.
    private func countingWeek(on day: CalendarDay) -> CountingWeek? {
        guard let index = plans.lastIndex(where: { $0.startDay <= day }),
              case .timesPerWeek = plans[index].recurrence else { return nil }
        let week = Week(containing: day)

        var first = index
        while first > 0, plans[first].startDay > week.monday,
              case .timesPerWeek = plans[first - 1].recurrence {
            first -= 1
        }

        var goal = 0
        for plan in plans[first...] where plan.startDay <= week.sunday {
            guard case .timesPerWeek(let count) = plan.recurrence else { break }
            goal = count
        }

        let days = week.days.filter { $0 >= plans[first].startDay }
        return CountingWeek(count: min(goal, days.count), days: days)
    }

    private func isCompleted(on day: CalendarDay) -> Bool {
        records[day] == .completed && isTimesPerWeek(on: day)
    }

    private func isSkipped(on day: CalendarDay) -> Bool {
        records[day] == .skipped && isTimesPerWeek(on: day)
    }

    private func isTimesPerWeek(on day: CalendarDay) -> Bool {
        if case .timesPerWeek = plan(on: day)?.recurrence { true } else { false }
    }
}
