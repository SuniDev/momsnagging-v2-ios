/// 습관 상세와 할 일 상세에서 쓰고 고른 값. 조건에 맞게 채워야 저장할 수 있다.
public struct ScheduleForm: Hashable, Sendable {
    public enum Target: Hashable, Sendable {
        case newTodo
        case newHabit
        case todo(Todo.ID)
        /// `viewedDay`는 수정을 누를 때 보고 있던 날짜. 이 날짜부터 바뀐다. (R6)
        case habit(Habit.ID, viewedDay: CalendarDay, today: CalendarDay)
    }

    public enum RecurrenceKind: CaseIterable, Sendable {
        case weekdays
        case timesPerWeek
    }

    public let target: Target
    public var title: LimitedText
    public var timing: LimitedText
    /// 할 일의 날짜, 또는 습관의 시작 날짜
    public var day: CalendarDay
    /// 이미 시작한 습관의 시작 날짜는 바꿀 수 없다. (R6)
    public let canChangeDay: Bool
    public var recurrenceKind = RecurrenceKind.weekdays
    /// 아직 고르지 않았으면 `nil`이다.
    public var timesPerWeek: Int?
    /// 잔소리 알림을 끄면 `nil`이다.
    public var reminder: TimeOfDay?

    /// 직접 고른 요일. 새 습관에서는 여기에 시작 날짜의 요일이 더해진다.
    private var pickedWeekdays: Set<Weekday> = []

    private init(
        _ target: Target, title: String = "", timing: String = "", reminder: TimeOfDay? = nil,
        day: CalendarDay, canChangeDay: Bool = true
    ) {
        self.target = target
        self.title = LimitedText(title, limit: 30)
        self.timing = LimitedText(timing, limit: 11)
        self.reminder = reminder
        self.day = day
        self.canChangeDay = canChangeDay
    }
}

// MARK: - 처음 값

extension ScheduleForm {
    public static func newTodo(on day: CalendarDay) -> ScheduleForm {
        ScheduleForm(.newTodo, day: day)
    }

    /// - Parameter title: 추천 습관을 골랐을 때 채워 둘 이름
    public static func newHabit(on day: CalendarDay, title: String = "") -> ScheduleForm {
        ScheduleForm(.newHabit, title: title, day: day)
    }

    /// 그날 목록에 보이는 일정을 수정한다. 보이지 않으면 `nil`이다.
    public init?(editing id: ScheduleItem.ID, in schedule: Schedule, on day: CalendarDay, today: CalendarDay) {
        if let todo = schedule.todo(id) {
            self.init(.todo(id), details: todo.details, day: todo.day, canChangeDay: true)
        } else if let habit = schedule.habit(id),
                  let details = habit.details(on: day),
                  let recurrence = habit.recurrence(on: day) {
            self.init(
                .habit(id, viewedDay: day, today: today),
                details: details, day: habit.startDay, canChangeDay: habit.startDay > today
            )
            switch recurrence {
            case .weekdays(let weekdays):
                pickedWeekdays = weekdays
            case .timesPerWeek(let count):
                recurrenceKind = .timesPerWeek
                timesPerWeek = count
            }
        } else {
            return nil
        }
    }

    private init(_ target: Target, details: ScheduleDetails, day: CalendarDay, canChangeDay: Bool) {
        self.init(
            target, title: details.title, timing: details.timing, reminder: details.reminder,
            day: day, canChangeDay: canChangeDay
        )
    }
}

// MARK: - 언제부터 바뀌는지 (R6)

extension ScheduleForm {
    /// 습관을 수정할 때 바뀌기 시작하는 날짜. 새로 만들거나 할 일이면 `nil`이다.
    public var changesFrom: CalendarDay? {
        if case .habit(_, let viewedDay, _) = target { viewedDay } else { nil }
    }
}

// MARK: - 이행 주기 (R2)

extension ScheduleForm {
    public var isHabit: Bool {
        switch target {
        case .newHabit, .habit: true
        case .newTodo, .todo: false
        }
    }

    public var weekdays: Set<Weekday> {
        target == .newHabit ? pickedWeekdays.union([day.weekday]) : pickedWeekdays
    }

    /// 새 습관에서 시작 날짜의 요일은 뺄 수 없다.
    public func isFixed(_ weekday: Weekday) -> Bool {
        target == .newHabit && weekday == day.weekday
    }

    public mutating func toggle(_ weekday: Weekday) {
        guard !isFixed(weekday) else { return }
        pickedWeekdays.formSymmetricDifference([weekday])
    }

    /// 할 일이거나 아직 덜 골랐으면 `nil`이다.
    public var recurrence: Recurrence? {
        guard isHabit else { return nil }
        let recurrence = switch recurrenceKind {
        case .weekdays: Recurrence.weekdays(weekdays)
        case .timesPerWeek: timesPerWeek.map(Recurrence.timesPerWeek)
        }
        guard let recurrence, recurrence.isValid else { return nil }
        return recurrence
    }
}

// MARK: - 이미 지난 알림 시각 (R15)

/// 고른 알림 시각이 이미 지나서 울리지 않는 것
public enum MissedReminder: Hashable, Sendable {
    /// 할 일은 하루뿐이라 한 번도 울리지 않는다.
    case always
    /// 습관은 오늘만 울리지 않고, 다음번부터 울린다.
    case today
}

extension ScheduleForm {
    /// 새로 고른 알림 시각이 이미 지났으면 돌려준다. 날짜와 알림을 바꾸지 않았으면 이미 아는 것이라 `nil`이다.
    public func missedReminder(
        replacing initial: ScheduleForm, today: CalendarDay, time: TimeOfDay
    ) -> MissedReminder? {
        guard let reminder, reminder != initial.reminder || day != initial.day else { return nil }
        switch target {
        case .newTodo, .todo:
            return (day, reminder) <= (today, time) ? .always : nil
        case .newHabit, .habit:
            // 시작 날짜를 옮기지 않은 수정은 보고 있던 날짜부터 바뀐다. (R6)
            let firstDay = day == initial.day ? changesFrom ?? day : day
            return isScheduled(on: today, from: firstDay) && reminder <= time ? .today : nil
        }
    }

    /// `firstDay`부터 이 주기로 하면 그날 해야 하는지
    private func isScheduled(on day: CalendarDay, from firstDay: CalendarDay) -> Bool {
        guard firstDay <= day else { return false }
        return switch recurrence {
        case .weekdays(let weekdays): weekdays.contains(day.weekday)
        case .timesPerWeek: true
        case nil: false
        }
    }
}

// MARK: - 저장할 수 있는지

extension ScheduleForm {
    /// 처음 값과 저장할 값이 다른지
    public func hasChanges(from initial: ScheduleForm) -> Bool {
        title.text != initial.title.text
            || timing.text != initial.timing.text
            || day != initial.day
            || reminder != initial.reminder
            || recurrence != initial.recurrence
    }

    /// 필수 항목을 모두 채워야 하고, 수정할 때는 하나라도 바뀌어야 한다.
    public func canSave(replacing initial: ScheduleForm) -> Bool {
        guard details != nil, !isHabit || recurrence != nil else { return false }
        return switch target {
        case .newTodo, .newHabit: true
        case .todo, .habit: hasChanges(from: initial)
        }
    }

    /// 저장한 뒤 홈에서 보여줄 날짜. 날짜를 바꾸지 않은 수정이면 `nil`이고, 보고 있던 날짜를 그대로 보여준다.
    public func dayToShow(replacing initial: ScheduleForm) -> CalendarDay? {
        switch target {
        case .newTodo, .newHabit: day
        case .todo, .habit: day == initial.day ? nil : day
        }
    }

    fileprivate var details: ScheduleDetails? {
        guard let title = title.value, let timing = timing.value else { return nil }
        return ScheduleDetails(title: title, timing: timing, reminder: reminder)
    }
}

// MARK: - 저장 (R6)

extension Schedule {
    /// 덜 채웠거나 바꿀 수 없는 일정이면 바꾸지 않고 `false`를 돌려준다.
    @discardableResult
    public mutating func save(_ form: ScheduleForm) -> Bool {
        guard let details = form.details else { return false }
        switch form.target {
        case .newTodo:
            add(Todo(day: form.day, details: details))
            return true
        case .newHabit:
            guard let recurrence = form.recurrence else { return false }
            add(Habit(startDay: form.day, details: details, recurrence: recurrence))
            return true
        case .todo(let id):
            return editTodo(id, day: form.day, details: details)
        case .habit(let id, let viewedDay, let today):
            guard let recurrence = form.recurrence, var habit = habit(id) else { return false }
            // 시작 날짜만 바꿨으면 뒤 날짜에 해 둔 수정을 덮지 않는다.
            if habit.details(on: viewedDay) != details || habit.recurrence(on: viewedDay) != recurrence {
                guard habit.edit(from: viewedDay, details: details, recurrence: recurrence) else { return false }
            }
            if habit.startDay != form.day {
                guard habit.changeStartDay(to: form.day, today: today) else { return false }
            }
            return updateHabit(id) {
                $0 = habit
                return true
            }
        }
    }
}
