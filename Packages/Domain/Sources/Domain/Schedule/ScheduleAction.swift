/// 목록을 열지 않고 일정 하나에 바로 하는 동작. 되돌리는 것은 목록에서 한다. (R17)
public enum ScheduleAction: String, CaseIterable, Sendable {
    case complete
    /// 할 일만 미룰 수 있다.
    case postpone
    /// N회 습관만 건너뛸 수 있다.
    case skip

    fileprivate var result: ScheduleItem.Status {
        switch self {
        case .complete: .completed
        case .postpone: .postponed
        case .skip: .skipped
        }
    }
}

/// 동작을 하지 않은 까닭 (R17)
public enum ScheduleActionRefusal: Error, Hashable, Sendable {
    /// 지웠거나 날짜를 바꿔서 그날에 없다.
    case notFound
    // 이미 다른 상태로 정했다. 목록에서 되돌려야 바꿀 수 있다. (R3)
    case alreadyCompleted
    case alreadyPostponed
    case alreadySkipped
    /// 이번 주에 더 건너뛸 수 없다. (R5)
    case noSkipsLeft
}

extension Schedule {
    /// 그날이 되었을 때 그 일정에 할 수 있는 동작 (R3, R5, R17)
    func actions(for item: ScheduleItem, on day: CalendarDay) -> [ScheduleAction] {
        switch item.kind {
        case .todo:
            return [.complete, .postpone]
        case .habit(.timesPerWeek):
            let remainingSkips = habit(item.id)?.remainingSkips(on: day, today: day) ?? 0
            return remainingSkips > 0 ? [.complete, .skip] : [.complete]
        case .habit(.weekdays):
            return [.complete]
        }
    }

    /// 그날의 일정 하나를 바꾼다. 이미 그렇게 되어 있으면 `false`를 돌려주고, 할 수 없으면 바꾸지 않고 까닭을 던진다.
    public mutating func perform(
        _ action: ScheduleAction, _ id: ScheduleItem.ID, on day: CalendarDay, today: CalendarDay
    ) throws(ScheduleActionRefusal) -> Bool {
        guard let status = items(on: day).first(where: { $0.id == id })?.status else { throw .notFound }
        guard status != action.result else { return false }
        switch status {
        case .pending: break
        case .completed: throw .alreadyCompleted
        case .postponed: throw .alreadyPostponed
        case .skipped: throw .alreadySkipped
        }

        switch action {
        case .complete:
            return setCompleted(true, id, on: day)
        case .postpone:
            return postponeTodo(id) != nil
        case .skip:
            guard updateHabit(id, { $0.skip(on: day, today: today) }) else { throw .noSkipsLeft }
            return true
        }
    }
}
