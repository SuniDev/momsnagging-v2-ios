import Foundation
import Testing
@testable import Domain

@Suite("잔소리 알림")
struct NaggingTests {
    private let friday = thisWeek[.friday]
    private let nine = TimeOfDay(hour: 9, minute: 0)
    private let noon = TimeOfDay(hour: 12, minute: 0)
    private let evening = TimeOfDay(hour: 19, minute: 30)

    private func details(_ title: String = "물 마시기", at reminder: TimeOfDay?) -> ScheduleDetails {
        ScheduleDetails(title: title, timing: "아무 때나", reminder: reminder)
    }

    /// 금요일 정오에 예약할 것
    private func naggings(
        _ schedule: Schedule, _ settings: NaggingSettings = NaggingSettings(), grades: GradeBook = GradeBook(),
        installedOn installedDay: CalendarDay = thisWeek[.monday],
        today: CalendarDay = thisWeek[.friday], time: TimeOfDay = TimeOfDay(hour: 12, minute: 0)
    ) -> [Nagging] {
        schedule.naggings(settings, grades: grades, installedOn: installedDay, today: today, time: time)
    }

    private func itemMoments(_ naggings: [Nagging]) -> [Nagging.Moment] {
        naggings.compactMap { if case .item = $0.reason { $0.moment } else { nil } }
    }

    private func itemDays(_ schedule: Schedule, count: Int = 7) -> [CalendarDay] {
        itemMoments(naggings(schedule)).prefix(count).compactMap {
            if case .once(let day, _) = $0 { day } else { nil }
        }
    }

    // MARK: - 종류

    @Test("R13 정기 잔소리는 정한 요일과 시각에 매주 한다")
    func regular() {
        let regulars = naggings(Schedule()).filter { if case .regular = $0.reason { true } else { false } }
        #expect(regulars.map(\.moment) == [
            .everyWeek(.monday, TimeOfDay(hour: 7, minute: 0)),
            .everyWeek(.tuesday, TimeOfDay(hour: 12, minute: 0)),
            .everyWeek(.wednesday, TimeOfDay(hour: 22, minute: 0)),
            .everyWeek(.thursday, TimeOfDay(hour: 16, minute: 0)),
            .everyWeek(.friday, TimeOfDay(hour: 14, minute: 0)),
            .everyWeek(.friday, TimeOfDay(hour: 22, minute: 0)),
            .everyWeek(.saturday, TimeOfDay(hour: 10, minute: 0)),
            .everyWeek(.saturday, TimeOfDay(hour: 22, minute: 0)),
            .everyWeek(.sunday, TimeOfDay(hour: 8, minute: 0))
        ])
    }

    private func weeklyReport(
        _ schedule: Schedule, grades: GradeBook = GradeBook(),
        installedOn installedDay: CalendarDay = thisWeek[.monday],
        today: CalendarDay = thisWeek[.friday], time: TimeOfDay = TimeOfDay(hour: 12, minute: 0)
    ) -> Nagging.Moment? {
        naggings(schedule, grades: grades, installedOn: installedDay, today: today, time: time)
            .first { $0.reason == .weeklyReport }?.moment
    }

    @Test("R13 습관이 있으면 주간 평가를 매주 월요일 9시에 알린다")
    func weeklyReportEveryWeek() {
        let habit = Habit(startDay: thisWeek[.monday], details: .sample, recurrence: .timesPerWeek(1))
        #expect(weeklyReport(Schedule(habits: [habit])) == .everyWeek(.monday, nine))
    }

    @Test("R13 성적이 나오지 않을 주에는 주간 평가를 알리지 않는다")
    func weeklyReportWithoutGrade() {
        #expect(weeklyReport(Schedule()) == nil)
        // 월요일 9시 전에 설치하면 지난주 성적이 없다.
        #expect(weeklyReport(Schedule(), today: thisWeek[.monday], time: TimeOfDay(hour: 8, minute: 30)) == nil)
        let old = Todo(day: thisWeek.previous[.friday], details: .sample, status: .completed)
        #expect(weeklyReport(Schedule(todos: [old]), installedOn: thisWeek.previous.monday) == nil)
    }

    @Test("R13 할 일만 있으면, 그 할 일이 있는 주의 다음 월요일에 한 번만 주간 평가를 알린다")
    func weeklyReportOnce() {
        let todo = Todo(day: thisWeek[.friday], details: .sample)
        #expect(weeklyReport(Schedule(todos: [todo])) == .once(thisWeek.next.monday, nine))
        let later = Todo(day: thisWeek.next[.wednesday], details: .sample)
        #expect(weeklyReport(Schedule(todos: [later])) == .once(thisWeek.next.next.monday, nine))
        #expect(weeklyReport(Schedule(todos: [todo, later])) == .once(thisWeek.next.monday, nine))
    }

    @Test("R13 다음 주에 시작하는 습관은 그 주가 끝난 뒤부터, 삭제한 습관은 마지막 주까지 주간 평가를 알린다")
    func weeklyReportHabitEdges() {
        let later = Habit(startDay: thisWeek.next[.wednesday], details: .sample, recurrence: .weekdays(everyDay))
        #expect(weeklyReport(Schedule(habits: [later])) == .once(thisWeek.next.next.monday, nine))

        // 몇 주 뒤에 시작하는 습관이 있어도, 그 사이 주에는 등급이 없으니 반복하지 않는다.
        let muchLater = Habit(startDay: thisWeek.next.next[.monday], details: .sample, recurrence: .timesPerWeek(3))
        let todo = Todo(day: thisWeek[.friday], details: .sample)
        #expect(weeklyReport(Schedule(todos: [todo], habits: [muchLater])) == .once(thisWeek.next.monday, nine))

        var deleted = Habit(startDay: thisWeek[.monday], details: .sample, recurrence: .weekdays(everyDay))
        deleted.delete(from: thisWeek[.friday])
        #expect(weeklyReport(Schedule(habits: [deleted])) == .once(thisWeek.next.monday, nine))

        // 월요일 9시 전에 설치하고 습관을 만들면, 오늘이 아니라 다음 월요일부터다.
        let new = Habit(startDay: thisWeek[.monday], details: .sample, recurrence: .weekdays(everyDay))
        let early = TimeOfDay(hour: 8, minute: 30)
        #expect(weeklyReport(Schedule(habits: [new]), today: thisWeek[.monday], time: early)
            == .once(thisWeek.next.monday, nine))
    }

    @Test("R13 월요일 9시까지는 지난주 성적을 알린다")
    func weeklyReportBoundary() {
        let todo = Todo(day: thisWeek[.friday], details: .sample)
        func moment(hour: Int, minute: Int) -> Nagging.Moment? {
            weeklyReport(
                Schedule(todos: [todo]), today: thisWeek.next.monday, time: TimeOfDay(hour: hour, minute: minute)
            )
        }
        #expect(moment(hour: 8, minute: 59) == .once(thisWeek.next.monday, nine))
        #expect(moment(hour: 9, minute: 0) == nil)
    }

    @Test("R10 R13 등급 없음으로 정한 지난주에 습관을 만들어도, 주간 평가는 다음 월요일부터 알린다")
    func weeklyReportAfterSettling() {
        let habit = Habit(startDay: thisWeek[.monday], details: .sample, recurrence: .weekdays(everyDay))
        let schedule = Schedule(habits: [habit])
        func moment(_ grades: GradeBook) -> Nagging.Moment? {
            weeklyReport(
                schedule, grades: grades, today: thisWeek.next.monday, time: TimeOfDay(hour: 8, minute: 30)
            )
        }
        #expect(moment(GradeBook(ungradedMondays: [thisWeek.monday])) == .once(thisWeek.next.next.monday, nine))
        #expect(moment(GradeBook(grades: [thisWeek.monday: .ga])) == .everyWeek(.monday, nine))
    }

    @Test("R13 사흘 연속 안 하면, 마지막으로 완료한 날에서 4일 뒤 8시에 알린다")
    func absence() {
        let eight = TimeOfDay(hour: 8, minute: 0)
        func absentMoment(_ schedule: Schedule, today: CalendarDay = thisWeek[.friday]) -> Nagging.Moment? {
            naggings(schedule, today: today).first { $0.reason == .absence }?.moment
        }

        // 한 번도 완료하지 않았으면 설치한 월요일부터 센다. 금요일 8시는 이미 지났다.
        #expect(absentMoment(Schedule(), today: thisWeek[.thursday]) == .once(friday, eight))
        #expect(absentMoment(Schedule()) == nil)

        var habit = Habit.starting(thisWeek[.monday], .weekdays(everyDay), completed: [.tuesday])
        let schedule = Schedule(habits: [habit])
        #expect(absentMoment(schedule) == .once(thisWeek[.saturday], eight))

        // 앞날의 일정을 미리 완료한 것은 세지 않는다.
        habit.setCompleted(true, on: thisWeek[.sunday])
        #expect(absentMoment(Schedule(habits: [habit])) == .once(thisWeek[.saturday], eight))

        // 건너뛴 날도 완료한 날이 아니다.
        var skipped = Habit(startDay: thisWeek[.monday], details: .sample, recurrence: .timesPerWeek(1))
        skipped.setCompleted(true, on: thisWeek[.tuesday])
        skipped.skip(on: friday, today: friday)
        #expect(skipped.status(on: friday) == .skipped)
        #expect(absentMoment(Schedule(habits: [skipped])) == .once(thisWeek[.saturday], eight))

        let todo = Todo(day: thisWeek[.thursday], details: .sample, status: .completed)
        #expect(absentMoment(Schedule(todos: [todo], habits: [habit])) == .once(thisWeek[.thursday].adding(days: 4), eight))
    }

    @Test("R13 사흘 연속 안 했을 때는 정한 시각까지만 예약한다")
    func absenceBoundary() {
        func isPlanned(hour: Int, minute: Int) -> Bool {
            naggings(Schedule(), time: TimeOfDay(hour: hour, minute: minute)).contains { $0.reason == .absence }
        }
        #expect(isPlanned(hour: 7, minute: 59))
        #expect(!isPlanned(hour: 8, minute: 0))
    }

    // MARK: - 끄는 설정

    @Test("R13 끈 종류만 빠지고, 일정에 정해 둔 시각은 남는다")
    func settings() {
        let schedule = Schedule(
            todos: [Todo(day: friday, details: details(at: evening))],
            habits: [Habit(startDay: friday, details: details(at: evening), recurrence: .weekdays([.friday]))]
        )
        let todoID = schedule.todos[0].id
        func kinds(_ settings: NaggingSettings) -> Set<String> {
            Set(naggings(schedule, settings, installedOn: friday).map {
                switch $0.reason {
                case .item(let id, _): id == todoID ? "할일" : "습관"
                case .weeklyReport: "주간 평가"
                case .regular: "정기"
                case .absence: "사흘"
                }
            })
        }
        #expect(kinds(NaggingSettings()) == ["할일", "습관", "주간 평가", "정기", "사흘"])
        #expect(kinds(NaggingSettings(todos: false)) == ["습관", "주간 평가", "정기", "사흘"])
        #expect(kinds(NaggingSettings(habits: false)) == ["할일", "주간 평가", "정기", "사흘"])
        #expect(kinds(NaggingSettings(weeklyReport: false)) == ["할일", "습관", "정기", "사흘"])
        #expect(kinds(NaggingSettings(others: false)) == ["할일", "습관", "주간 평가"])
        #expect(schedule.todos[0].details.reminder == evening)
    }

    @Test("R13 전체 알림은 네 가지가 모두 켜져 있을 때만 켜진 것이다")
    func allSettings() {
        var settings = NaggingSettings()
        #expect(settings.isAllOn)
        for path in [\NaggingSettings.todos, \.habits, \.weeklyReport, \.others] {
            settings[keyPath: path] = false
            #expect(!settings.isAllOn)
            settings.isAllOn = true
            #expect(settings == NaggingSettings())
        }
        settings.isAllOn = false
        #expect(settings == NaggingSettings(todos: false, habits: false, weeklyReport: false, others: false))
        #expect(naggings(Schedule(), settings).isEmpty)
    }

    // MARK: - 알리지 않는 경우

    @Test("R15 완료했거나 미룬 할 일은 알리지 않고, 미뤄서 생긴 다음 날 할 일은 알린다")
    func todos() throws {
        let todo = Todo(day: friday, details: details(at: evening))
        var schedule = Schedule(todos: [todo])
        #expect(itemMoments(naggings(schedule)) == [.once(friday, evening)])

        schedule.setTodoCompleted(true, todo.id)
        #expect(itemMoments(naggings(schedule)).isEmpty)

        schedule.setTodoCompleted(false, todo.id)
        _ = try schedule.requirePostpone(todo.id)
        #expect(itemMoments(naggings(schedule)) == [.once(thisWeek[.saturday], evening)])
    }

    @Test("R15 이미 지난 시각은 알리지 않는다")
    func pastTime() {
        let schedule = Schedule(todos: [
            Todo(day: thisWeek[.thursday], details: details(at: evening)),
            Todo(day: friday, details: details(at: TimeOfDay(hour: 11, minute: 55))),
            Todo(day: friday, details: details(at: noon)),
            Todo(day: friday, details: details(at: TimeOfDay(hour: 12, minute: 5))),
            Todo(day: friday, details: details(at: nil))
        ])
        #expect(itemMoments(naggings(schedule)) == [.once(friday, TimeOfDay(hour: 12, minute: 5))])
    }

    @Test("R15 요일 습관은 고른 요일마다 알리고, 완료한 날은 빠진다")
    func weekdayHabit() {
        var habit = Habit(
            startDay: thisWeek[.monday], details: details(at: evening), recurrence: .weekdays([.monday, .friday])
        )
        let monday = thisWeek.next[.monday]
        #expect(itemDays(Schedule(habits: [habit]), count: 3) == [friday, monday, thisWeek.next[.friday]])
        habit.setCompleted(true, on: friday)
        #expect(itemDays(Schedule(habits: [habit]), count: 2) == [monday, thisWeek.next[.friday]])
        habit.delete(from: thisWeek.next[.friday])
        #expect(itemDays(Schedule(habits: [habit])) == [monday])
    }

    @Test("R15 이번 주 목표를 채운 N회 습관은 다음 주부터 알리고, 건너뛴 날은 빠진다")
    func timesPerWeekHabit() {
        var habit = Habit(startDay: thisWeek[.monday], details: details(at: evening), recurrence: .timesPerWeek(2))
        habit.setCompleted(true, on: thisWeek[.monday])
        habit.skip(on: thisWeek[.saturday], today: friday)
        #expect(itemDays(Schedule(habits: [habit]), count: 3) == [friday, thisWeek[.sunday], thisWeek.next[.monday]])

        habit.setCompleted(true, on: thisWeek[.wednesday])
        #expect(itemDays(Schedule(habits: [habit]), count: 1) == [thisWeek.next[.monday]])
    }

    @Test("R6 R14 앞으로 바꿔 둔 이름과 시각대로 알린다")
    func editedHabit() {
        var habit = Habit(startDay: friday, details: details(at: evening), recurrence: .weekdays(everyDay))
        habit.edit(from: thisWeek[.sunday], details: details("물 두 잔", at: noon), recurrence: .weekdays(everyDay))
        let items = naggings(Schedule(habits: [habit])).compactMap { nagging -> String? in
            if case .item(_, let title) = nagging.reason { title } else { nil }
        }
        #expect(items.prefix(3) == ["물 마시기", "물 마시기", "물 두 잔"])
        #expect(itemMoments(naggings(Schedule(habits: [habit])))[2] == .once(thisWeek[.sunday], noon))

        // 처음에는 알림이 없다가 일요일부터 켠 습관
        var quiet = Habit(startDay: friday, details: details(at: nil), recurrence: .weekdays(everyDay))
        quiet.edit(from: thisWeek[.sunday], details: details(at: noon), recurrence: .weekdays(everyDay))
        #expect(itemMoments(naggings(Schedule(habits: [quiet]))).first == .once(thisWeek[.sunday], noon))
    }

    // MARK: - 개수

    @Test("R16 일정 알림은 가까운 시각부터 50개까지, 모두 합쳐 64개를 넘지 않는다")
    func limit() {
        let habits = (0..<9).map { index in
            Habit(
                startDay: thisWeek[.monday], details: details(at: TimeOfDay(hour: 22 - index, minute: 0)),
                recurrence: .weekdays(everyDay)
            )
        }
        let all = naggings(Schedule(habits: habits), installedOn: friday)
        let moments = itemMoments(all)
        #expect(moments.count == 50)
        #expect(all.count == 61)
        // 오후 2시부터 10시까지 하루에 아홉 개씩이라, 여섯째 날은 다섯 개만 들어간다.
        #expect(moments.prefix(9) == (14...22).map { .once(friday, TimeOfDay(hour: $0, minute: 0)) }[...])
        #expect(moments.last == .once(friday.adding(days: 5), TimeOfDay(hour: 18, minute: 0)))
    }

    @Test("R16 일주일에 한 번 하는 습관 하나만 있어도 몇 달 치를 예약한다")
    func sparse() {
        let habit = Habit(startDay: friday, details: details(at: evening), recurrence: .weekdays([.friday]))
        #expect(itemMoments(naggings(Schedule(habits: [habit]))).count == 50)
    }
}
