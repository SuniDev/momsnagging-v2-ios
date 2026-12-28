/// 설치한 날부터 오늘까지의 통계. (R12)
public struct Statistics: Hashable, Sendable {
    /// 엄마와 함께한 지. 설치한 날이 1일이다.
    public let daysTogether: Int
    /// 전체 수행: 하루 수행률이 100%인 날 수
    public let fullDays: Int
    /// 일부 수행: 하루 수행률이 0%보다 크고 100%보다 작은 날 수
    public let partialDays: Int
    public let completedHabits: Int
    public let completedTodos: Int
    public let diaries: Int
    /// 완료한 일정 ÷ 해야 했던 일정. 해야 했던 일정이 없으면 `nil`이다.
    /// 오늘은 아직 끝나지 않아서, 안 한 일정은 빼고 센다.
    public let averagePercent: Int?

    public init(
        _ schedule: Schedule,
        installedOn installedDay: CalendarDay,
        today: CalendarDay,
        diaryDays: [CalendarDay]
    ) {
        // 기기 날짜를 설치한 날보다 앞으로 돌려도 1일이다.
        daysTogether = max(1, installedDay.days(until: today) + 1)
        let progresses = (0..<daysTogether)
            .map(installedDay.adding(days:))
            .filter { $0 <= today }
            .compactMap(schedule.progress)
        let isCounted = { (day: CalendarDay) in installedDay <= day && day <= today }

        fullDays = progresses.count { $0.completed == $0.required }
        partialDays = progresses.count { $0.completed > 0 && $0.completed < $0.required }
        completedHabits = schedule.habits.reduce(0) { total, habit in
            total + habit.records.keys.count { isCounted($0) && habit.status(on: $0) == .completed }
        }
        completedTodos = schedule.todos.count { isCounted($0.day) && $0.status == .completed }
        diaries = diaryDays.count(where: isCounted)

        let pendingToday = isCounted(today) ? schedule.progress(on: today).map { $0.required - $0.completed } : nil
        let average = DayProgress(
            completed: progresses.reduce(0) { $0 + $1.completed },
            required: progresses.reduce(0) { $0 + $1.required } - (pendingToday ?? 0)
        )
        averagePercent = average.map { Int(($0.rate * 100).rounded()) }
    }
}
