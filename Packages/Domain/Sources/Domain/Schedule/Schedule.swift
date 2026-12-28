import Foundation

/// 앱에 있는 모든 할 일과 습관
public struct Schedule: Hashable, Sendable {
    public private(set) var todos: [Todo]
    public private(set) var habits: [Habit]

    public init(todos: [Todo] = [], habits: [Habit] = []) {
        self.todos = todos
        self.habits = habits
    }

    public func todo(_ id: Todo.ID) -> Todo? {
        todos.first { $0.id == id }
    }

    public func habit(_ id: Habit.ID) -> Habit? {
        habits.first { $0.id == id }
    }
}

// MARK: - 순서 (R6)

extension Schedule {
    /// 어느 날짜의 목록을 `ids` 순서로 바꾼다. `ids`에 없는 일정의 자리는 그대로다.
    /// 없는 일정이나 겹친 일정이 섞여 있으면 바꾸지 않고 `false`를 돌려준다.
    @discardableResult
    public mutating func reorder(_ ids: [ScheduleItem.ID]) -> Bool {
        let entries = inOrder(
            todos.map { ($0.position, (id: $0.id, position: $0.position)) }
                + habits.map { ($0.position, (id: $0.id, position: $0.position)) }
        )
        let moving = Set(ids)
        guard moving.count == ids.count, moving.isSubset(of: entries.map(\.id)) else { return false }

        var remaining = ids.makeIterator()
        var positions: [ScheduleItem.ID: Int] = [:]
        var last = Int.min
        for entry in entries {
            // 자리 번호가 겹쳐 있으면 뒤로 하나씩 밀어 구분한다.
            last = last < entry.position ? entry.position : last + 1
            let id = moving.contains(entry.id) ? remaining.next() ?? entry.id : entry.id
            positions[id] = last
        }

        for index in todos.indices { todos[index].position = positions[todos[index].id] ?? 0 }
        for index in habits.indices { habits[index].position = positions[habits[index].id] ?? 0 }
        return true
    }

    /// 자리 번호가 같으면 먼저 있던 것이 위에 온다.
    func inOrder<Value>(_ entries: [(position: Int, value: Value)]) -> [Value] {
        entries.enumerated()
            .sorted { ($0.element.position, $0.offset) < ($1.element.position, $1.offset) }
            .map(\.element.value)
    }

    /// 새 일정은 맨 아래에 붙는다.
    private var nextPosition: Int {
        max(todos.map(\.position).max() ?? -1, habits.map(\.position).max() ?? -1) + 1
    }
}

// MARK: - 습관

extension Schedule {
    public mutating func add(_ habit: Habit) {
        var habit = habit
        habit.position = nextPosition
        habits.append(habit)
    }

    /// 습관 하나를 바꾼다. 없는 습관이거나 `change`가 바꾸지 않았으면 `false`를 돌려준다.
    @discardableResult
    public mutating func updateHabit(_ id: Habit.ID, _ change: (inout Habit) -> Bool) -> Bool {
        guard let index = habits.firstIndex(where: { $0.id == id }) else { return false }
        return change(&habits[index])
    }

    /// 지난 기록까지 모두 지운다.
    mutating func removeHabit(_ id: Habit.ID) {
        habits.removeAll { $0.id == id }
    }
}

// MARK: - 할 일 (R3, R4, R6)

extension Schedule {
    public mutating func add(_ todo: Todo) {
        var todo = todo
        todo.position = nextPosition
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
        add(next)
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

    /// 미룸을 취소하면 함께 지워질 할 일. 원래 할 일과 달라졌을 때만 돌려주고, 이때는 묻고 나서 취소한다. (R4)
    public func editedTodoRemoved(byCancelling id: Todo.ID) -> Todo? {
        guard canCancelPostponement(of: id),
              let original = todo(id),
              case .postponed(let nextID) = original.status,
              let next = todo(nextID) else { return nil }
        let isUntouched = next.day == original.day.adding(days: 1) && next.details == original.details
        return isUntouched ? nil : next
    }

    @discardableResult
    public mutating func editTodo(_ id: Todo.ID, day: CalendarDay, details: ScheduleDetails) -> Bool {
        guard let index = index(of: id) else { return false }
        todos[index].day = day
        todos[index].details = details
        return true
    }

    /// 두 번 미룬 할 일의 가운데 것을 지우면 앞뒤를 이어 준다.
    /// 잇지 않으면 처음 것의 미룸을 취소했을 때 마지막 것이 남아 같은 할 일이 두 개가 된다. (R4)
    public mutating func deleteTodo(_ id: Todo.ID) {
        if let status = todo(id)?.status, case .postponed = status,
           let previous = todos.firstIndex(where: { $0.status == .postponed(next: id) }) {
            todos[previous].status = status
        }
        todos.removeAll { $0.id == id }
    }

    private func index(of id: Todo.ID) -> Int? {
        todos.firstIndex { $0.id == id }
    }
}
