/// 예약할 잔소리 알림 하나 (R13)
public struct Nagging: Hashable, Sendable {
    public enum Reason: Hashable, Sendable {
        case item(ScheduleItem.ID, title: String)
        case weeklyReport
        case regular(RegularNagging)
        /// 사흘 연속 아무것도 하지 않았을 때
        case absence
    }

    public enum Moment: Hashable, Sendable {
        case once(CalendarDay, TimeOfDay)
        case everyWeek(Weekday, TimeOfDay)
    }

    public let reason: Reason
    public let moment: Moment

    public init(reason: Reason, moment: Moment) {
        self.reason = reason
        self.moment = moment
    }

    /// iOS는 앱 하나에 예약 알림을 64개까지만 유지해서, 일정 알림은 가까운 것부터 여기까지만 예약한다. (R16)
    public static let itemLimit = 50
    /// 일정 알림을 찾아볼 기간. 일주일에 한 번 하는 습관 하나만 있어도 `itemLimit`을 거의 채운다.
    static let searchDays = 366
    static let weeklyReport = Nagging(
        reason: .weeklyReport, moment: .everyWeek(.monday, TimeOfDay(hour: 9, minute: 0))
    )
    static let absenceTime = TimeOfDay(hour: 8, minute: 0)
}

extension Schedule {
    /// 지금 예약해 두어야 할 잔소리를 모두 구한다. (R13, R15, R16)
    /// - Parameter time: 지금 시각. 오늘 이 시각까지의 잔소리는 이미 지난 것이다.
    public func naggings(
        _ settings: NaggingSettings, installedOn installedDay: CalendarDay, today: CalendarDay, time: TimeOfDay
    ) -> [Nagging] {
        var naggings: [Nagging] = []
        if settings.others {
            naggings += RegularNagging.allCases.map {
                Nagging(reason: .regular($0), moment: .everyWeek($0.weekday, $0.time))
            }
            let absentDay = (lastCompletedDay(by: today) ?? installedDay).adding(days: 4)
            if (today, time) < (absentDay, Nagging.absenceTime) {
                naggings.append(Nagging(reason: .absence, moment: .once(absentDay, Nagging.absenceTime)))
            }
        }
        if settings.weeklyReport { naggings.append(.weeklyReport) }
        return naggings + itemNaggings(settings, today: today, time: time)
    }

    private func itemNaggings(_ settings: NaggingSettings, today: CalendarDay, time: TimeOfDay) -> [Nagging] {
        // 알림이 없는 일정까지 날마다 다시 보지 않게 먼저 골라 둔다.
        let candidates = Schedule(
            todos: settings.todos ? todos.filter { $0.day >= today && $0.details.reminder != nil } : [],
            habits: settings.habits ? habits.filter { $0.plans.contains { $0.details.reminder != nil } } : []
        )
        guard !candidates.todos.isEmpty || !candidates.habits.isEmpty else { return [] }

        var naggings: [Nagging] = []
        for day in (0..<Nagging.searchDays).lazy.map(today.adding(days:)) {
            naggings += candidates.items(on: day)
                .filter { $0.status == .pending && candidates.habit($0.id)?.hasMetWeeklyGoal(on: day) != true }
                .compactMap { item in item.details.reminder.map { (item, $0) } }
                .filter { (today, time) < (day, $0.1) }
                .sorted { $0.1 < $1.1 }
                .map { item, reminder in
                    Nagging(reason: .item(item.id, title: item.details.title), moment: .once(day, reminder))
                }
            if naggings.count >= Nagging.itemLimit { break }
        }
        return Array(naggings.prefix(Nagging.itemLimit))
    }

    /// 마지막으로 일정을 완료한 날. 앞날의 일정을 미리 완료한 것은 세지 않는다.
    private func lastCompletedDay(by today: CalendarDay) -> CalendarDay? {
        let todoDays = todos.lazy.filter { $0.status == .completed }.map(\.day)
        let habitDays = habits.lazy.flatMap { habit in
            habit.records.keys.lazy.filter { habit.status(on: $0) == .completed }
        }
        return [todoDays.filter { $0 <= today }.max(), habitDays.filter { $0 <= today }.max()].compactMap(\.self).max()
    }
}
