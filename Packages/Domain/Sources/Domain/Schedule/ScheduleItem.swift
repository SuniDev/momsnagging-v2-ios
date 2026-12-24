import Foundation

/// 어느 날짜의 목록에 보이는 한 줄. 할 일과 습관을 나누지 않고 한 목록에 보여준다.
public struct ScheduleItem: Identifiable, Hashable, Sendable {
    public enum Kind: Hashable, Sendable {
        case todo
        case habit(Recurrence)
    }

    public enum Status: Hashable, Sendable {
        case pending
        case completed
        /// 할 일만 미룰 수 있다.
        case postponed
        /// N회 습관만 건너뛸 수 있다.
        case skipped
    }

    /// 할 일이나 습관의 id
    public let id: UUID
    public let kind: Kind
    public let details: ScheduleDetails
    public let status: Status
}

extension Schedule {
    /// 그날 보이는 일정을 정한 순서대로 돌려준다. (R2, R6)
    public func items(on day: CalendarDay) -> [ScheduleItem] {
        inOrder(
            todos.filter { $0.day == day }.map { ($0.position, ScheduleItem($0)) }
                + habits.compactMap { habit in ScheduleItem(habit, on: day).map { (habit.position, $0) } }
        )
    }

    /// 체크박스를 바꾼다. 미루거나 건너뛴 일정, 그날 보이지 않는 일정이면 바꾸지 않고 `false`를 돌려준다. (R3)
    @discardableResult
    public mutating func setCompleted(_ isCompleted: Bool, _ id: ScheduleItem.ID, on day: CalendarDay) -> Bool {
        if todo(id) != nil { return setTodoCompleted(isCompleted, id) }
        return updateHabit(id) { $0.setCompleted(isCompleted, on: day) }
    }

    /// 할 일은 바로 지우고, 습관은 보고 있던 날짜부터 보이지 않게 한다. (R6)
    public mutating func delete(_ id: ScheduleItem.ID, from day: CalendarDay) {
        if let habit = habit(id), habit.startDay < day {
            updateHabit(id) {
                $0.delete(from: day)
                return true
            }
        } else {
            removeHabit(id)
            deleteTodo(id)
        }
    }
}

extension ScheduleItem {
    fileprivate init(_ todo: Todo) {
        id = todo.id
        kind = .todo
        details = todo.details
        status = switch todo.status {
        case .pending: .pending
        case .completed: .completed
        case .postponed: .postponed
        }
    }

    /// 그날 보이지 않는 습관이면 `nil`이다.
    fileprivate init?(_ habit: Habit, on day: CalendarDay) {
        guard let details = habit.details(on: day),
              let recurrence = habit.recurrence(on: day),
              let status = habit.status(on: day) else { return nil }
        id = habit.id
        kind = .habit(recurrence)
        self.details = details
        self.status = switch status {
        case .pending: .pending
        case .completed: .completed
        case .skipped: .skipped
        }
    }
}
