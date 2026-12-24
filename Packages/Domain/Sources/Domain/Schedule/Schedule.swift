import Foundation

/// 앱에 있는 모든 할 일과 습관
public struct Schedule: Hashable, Sendable {
    public private(set) var todos: [Todo]
    public var habits: [Habit]

    public init(todos: [Todo] = [], habits: [Habit] = []) {
        self.todos = todos
        self.habits = habits
    }

    public func todo(_ id: Todo.ID) -> Todo? {
        todos.first { $0.id == id }
    }
}

// MARK: - 할 일 (R3, R4, R6)

extension Schedule {
    public mutating func add(_ todo: Todo) {
        todos.append(todo)
    }

    /// 체크박스를 바꾼다. 미룬 할 일이면 바꾸지 않고 `false`를 돌려준다.
    @discardableResult
    public mutating func setTodoCompleted(_ isCompleted: Bool, _ id: Todo.ID) -> Bool {
        guard let index = index(of: id), !todos[index].isPostponed else { return false }
        todos[index].status = isCompleted ? .completed : .pending
        return true
    }

    /// 그 할 일 날짜의 다음 날에 같은 할 일을 만들고, 새 할 일의 id를 돌려준다.
    /// `안 함`이 아니면 미루지 않고 `nil`을 돌려준다.
    public mutating func postponeTodo(_ id: Todo.ID) -> Todo.ID? {
        guard let index = index(of: id), todos[index].status == .pending else { return nil }
        let next = Todo(day: todos[index].day.adding(days: 1), details: todos[index].details)
        todos[index].status = .postponed(next: next.id)
        todos.append(next)
        return next.id
    }

    /// 다음 날 할 일을 이미 완료했거나 다시 미뤘으면 취소할 수 없다.
    public func canCancelPostponement(of id: Todo.ID) -> Bool {
        guard case .postponed(let nextID) = todo(id)?.status else { return false }
        guard let next = todo(nextID) else { return true }
        return next.status == .pending
    }

    /// 원래 할 일을 `안 함`으로 되돌리고, 다음 날 생겼던 할 일을 지운다.
    @discardableResult
    public mutating func cancelPostponement(of id: Todo.ID) -> Bool {
        guard canCancelPostponement(of: id),
              let index = index(of: id),
              case .postponed(let nextID) = todos[index].status else { return false }
        todos[index].status = .pending
        deleteTodo(nextID)
        return true
    }

    @discardableResult
    public mutating func editTodo(_ id: Todo.ID, day: CalendarDay, details: ScheduleDetails) -> Bool {
        guard let index = index(of: id) else { return false }
        todos[index].day = day
        todos[index].details = details
        return true
    }

    public mutating func deleteTodo(_ id: Todo.ID) {
        todos.removeAll { $0.id == id }
    }

    private func index(of id: Todo.ID) -> Int? {
        todos.firstIndex { $0.id == id }
    }
}
