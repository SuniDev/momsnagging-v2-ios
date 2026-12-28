import Domain

// Domain 값과 저장하는 값 사이를 바꾼다. 읽을 수 없는 값이면 `nil`이다.

nonisolated extension CalendarDay {
    var storageValue: Int { year * 10_000 + month * 100 + day }

    init?(storageValue: Int) {
        self.init(year: storageValue / 10_000, month: storageValue / 100 % 100, day: storageValue % 100)
    }
}

nonisolated extension TimeOfDay {
    var minutesFromMidnight: Int { hour * 60 + minute }

    init(minutesFromMidnight minutes: Int) {
        self.init(hour: minutes / 60, minute: minutes % 60)
    }
}

nonisolated extension Habit.Record {
    var storageValue: String {
        switch self {
        case .completed: "completed"
        case .skipped: "skipped"
        }
    }

    init?(storageValue: String) {
        switch storageValue {
        case "completed": self = .completed
        case "skipped": self = .skipped
        default: return nil
        }
    }
}

// MARK: - 프로필

nonisolated extension ProfileModel {
    var value: UserProfile? {
        guard let installedDay = CalendarDay(storageValue: installedDay),
              let nickname,
              let personality = MomPersonality(rawValue: personality) else { return nil }
        return UserProfile(
            installedDay: installedDay,
            nickname: nickname,
            resolution: resolution,
            personality: personality,
            naggingSettings: NaggingSettings(
                todos: todoNaggings, habits: habitNaggings,
                weeklyReport: weeklyReportNaggings, others: otherNaggings
            )
        )
    }

    func update(from profile: UserProfile) {
        installedDay = profile.installedDay.storageValue
        resolution = profile.resolution
        personality = profile.personality.rawValue
        todoNaggings = profile.naggingSettings.todos
        habitNaggings = profile.naggingSettings.habits
        weeklyReportNaggings = profile.naggingSettings.weeklyReport
        otherNaggings = profile.naggingSettings.others
        switch profile.nickname {
        case .son: (nicknameKind, customNickname) = ("son", "")
        case .daughter: (nicknameKind, customNickname) = ("daughter", "")
        case .custom(let custom): (nicknameKind, customNickname) = ("custom", custom.text)
        }
    }

    private var nickname: Nickname? {
        switch nicknameKind {
        case "son": .son
        case "daughter": .daughter
        case "custom": Nickname(custom: customNickname)
        default: nil
        }
    }
}

// MARK: - 할 일

nonisolated extension TodoModel {
    var value: Todo? {
        guard let day = CalendarDay(storageValue: day), let todoStatus else { return nil }
        return Todo(
            id: id,
            day: day,
            details: ScheduleDetails(
                title: title, timing: timing, reminder: reminderMinute.map(TimeOfDay.init(minutesFromMidnight:))
            ),
            status: todoStatus,
            position: position
        )
    }

    func update(from todo: Todo) {
        day = todo.day.storageValue
        position = todo.position
        title = todo.details.title
        timing = todo.details.timing
        reminderMinute = todo.details.reminder?.minutesFromMidnight
        switch todo.status {
        case .pending: (status, postponedTo) = ("pending", nil)
        case .completed: (status, postponedTo) = ("completed", nil)
        case .postponed(let next): (status, postponedTo) = ("postponed", next)
        }
    }

    private var todoStatus: Todo.Status? {
        switch (status, postponedTo) {
        case ("pending", _): .pending
        case ("completed", _): .completed
        case ("postponed", let next?): .postponed(next: next)
        default: nil
        }
    }
}

// MARK: - 습관

nonisolated extension HabitModel {
    var value: Habit? {
        let plans = (plans ?? []).compactMap(\.value)
        let records = (records ?? []).compactMap { record -> (CalendarDay, Habit.Record)? in
            guard let day = CalendarDay(storageValue: record.day),
                  let kind = Habit.Record(storageValue: record.kind) else { return nil }
            return (day, kind)
        }
        return Habit(
            id: id,
            plans: plans,
            deletedFrom: deletedFrom.flatMap(CalendarDay.init(storageValue:)),
            records: Dictionary(records) { _, last in last },
            position: position
        )
    }
}

nonisolated extension HabitPlanModel {
    var value: Habit.Plan? {
        let recurrence = timesPerWeek.map(Recurrence.timesPerWeek)
            ?? .weekdays(Set(weekdays.compactMap(Weekday.init(rawValue:))))
        guard let startDay = CalendarDay(storageValue: startDay), recurrence.isValid else { return nil }
        return Habit.Plan(
            startDay: startDay,
            details: ScheduleDetails(
                title: title, timing: timing, reminder: reminderMinute.map(TimeOfDay.init(minutesFromMidnight:))
            ),
            recurrence: recurrence
        )
    }

    convenience init(_ plan: Habit.Plan) {
        self.init()
        startDay = plan.startDay.storageValue
        title = plan.details.title
        timing = plan.details.timing
        reminderMinute = plan.details.reminder?.minutesFromMidnight
        switch plan.recurrence {
        case .weekdays(let days): weekdays = days.map(\.rawValue).sorted()
        case .timesPerWeek(let count): timesPerWeek = count
        }
    }
}

// MARK: - 성적과 일기

nonisolated extension GradeModel {
    var value: (monday: CalendarDay, grade: WeeklyGrade, isUnseen: Bool)? {
        guard let monday = CalendarDay(storageValue: monday),
              let grade = WeeklyGrade(rawValue: grade) else { return nil }
        return (monday, grade, isUnseen)
    }

    /// `등급 없음`으로 정한 주의 월요일. 등급이 있으면 `nil`이다.
    var ungradedMonday: CalendarDay? {
        grade.isEmpty ? CalendarDay(storageValue: monday) : nil
    }
}

nonisolated extension DiaryModel {
    var value: Diary? {
        CalendarDay(storageValue: day).map { Diary(day: $0, title: title, content: content) }
    }
}
