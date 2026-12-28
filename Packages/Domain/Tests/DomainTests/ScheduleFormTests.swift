import Foundation
import Testing
@testable import Domain

@Suite("습관 상세와 할 일 상세의 입력")
struct ScheduleFormTests {
    private let friday = thisWeek[.friday]

    /// 필수 항목을 모두 채운 새 습관
    private func filledHabit(on day: CalendarDay? = nil) -> ScheduleForm {
        var form = ScheduleForm.newHabit(on: day ?? friday)
        form.title.input = "물 마시기"
        form.timing.input = "아무때나"
        return form
    }

    private func editForm(
        _ habit: Habit, on day: CalendarDay, today: CalendarDay
    ) throws -> ScheduleForm {
        let form = ScheduleForm(editing: habit.id, in: Schedule(habits: [habit]), on: day, today: today)
        return try #require(form)
    }

    // MARK: - 글자 수

    @Test("이름은 앞뒤 공백을 빼고 1~30자다", arguments: [
        ("", nil),
        ("   ", nil),
        (" 물 마시기 ", "물 마시기"),
        (String(repeating: "가", count: 30), String(repeating: "가", count: 30)),
        (String(repeating: "가", count: 31), nil),
        ("👨‍👩‍👧‍👦 가족 식사", "👨‍👩‍👧‍👦 가족 식사")
    ] as [(String, String?)])
    func title(input: String, value: String?) {
        var form = ScheduleForm.newTodo(on: friday)
        form.title.input = input
        #expect(form.title.value == value)
    }

    @Test("수행 시간은 1~11자다")
    func timing() {
        var form = ScheduleForm.newTodo(on: friday)
        #expect(form.timing.value == nil)
        form.timing.input = String(repeating: "가", count: 11)
        #expect(form.timing.value != nil)
        form.timing.input += "가"
        #expect(form.timing.value == nil)
        #expect(form.timing.isTooLong)
        #expect(form.timing.count == 12)
    }

    // MARK: - 완료를 누를 수 있는지

    @Test("필수 항목을 모두 채워야 저장할 수 있다")
    func requiredFields() {
        let initial = ScheduleForm.newHabit(on: friday)
        var form = initial
        #expect(!form.canSave(replacing: initial))
        form.title.input = "물 마시기"
        #expect(!form.canSave(replacing: initial))
        form.timing.input = "아무때나"
        #expect(form.canSave(replacing: initial))
        form.recurrenceKind = .timesPerWeek
        #expect(!form.canSave(replacing: initial))
        form.timesPerWeek = 3
        #expect(form.canSave(replacing: initial))
    }

    @Test("추천 습관은 이름이 채워져 있고, 새로 만드는 것이라 바꾸지 않아도 저장할 수 있다")
    func recommendedHabit() {
        var initial = ScheduleForm.newHabit(on: friday, title: "스트레칭하기")
        #expect(initial.title.value == "스트레칭하기")
        #expect(!initial.canSave(replacing: initial))
        initial.timing.input = "자기 전"
        #expect(initial.canSave(replacing: initial))
    }

    @Test("수정할 때는 하나라도 바뀌어야 저장할 수 있다", arguments: [
        { $0.title.input = "물 두 잔 마시기" },
        { $0.timing.input = "자기 전" },
        { $0.reminder = TimeOfDay(hour: 9, minute: 0) },
        { $0.toggle(.monday) },
        { $0.recurrenceKind = .timesPerWeek; $0.timesPerWeek = 2 }
    ] as [@Sendable (inout ScheduleForm) -> Void])
    func changeRequired(change: @Sendable (inout ScheduleForm) -> Void) throws {
        let initial = try editForm(.ongoing(.weekdays([.friday])), on: friday, today: friday)
        var form = initial
        #expect(!form.hasChanges(from: initial))
        #expect(!form.canSave(replacing: initial))
        change(&form)
        #expect(form.hasChanges(from: initial))
        #expect(form.canSave(replacing: initial))
    }

    @Test("바꿨다가 되돌리거나 저장할 값이 같으면 바뀐 것이 아니다")
    func revertedChange() throws {
        let initial = try editForm(.ongoing(.weekdays([.friday])), on: friday, today: friday)
        var form = initial
        form.title.input += " "
        form.recurrenceKind = .timesPerWeek
        form.timesPerWeek = 3
        form.recurrenceKind = .weekdays
        form.toggle(.monday)
        form.toggle(.monday)
        #expect(!form.hasChanges(from: initial))
    }

    @Test("필수 항목을 지우면 바뀐 것이지만 저장할 수는 없다")
    func clearedField() throws {
        let initial = try editForm(.ongoing(.weekdays([.friday])), on: friday, today: friday)
        var form = initial
        form.title.input = ""
        #expect(form.hasChanges(from: initial))
        #expect(!form.canSave(replacing: initial))
    }

    // MARK: - 이행 주기

    @Test("새로 만들 때 시작 날짜의 요일은 항상 골라져 있고 뺄 수 없다")
    func startWeekdayIsFixed() {
        var form = filledHabit()
        #expect(form.weekdays == [.friday])
        #expect(form.isFixed(.friday))
        form.toggle(.friday)
        #expect(form.weekdays == [.friday])

        form.toggle(.monday)
        #expect(form.weekdays == [.monday, .friday])
        form.toggle(.monday)
        #expect(form.weekdays == [.friday])
    }

    @Test("시작 날짜를 옮기면 새 요일이 골라지고, 직접 고른 요일만 남는다")
    func startWeekdayFollowsDay() {
        var form = filledHabit()
        form.toggle(.friday)
        form.toggle(.monday)
        form.day = thisWeek[.wednesday]
        #expect(form.weekdays == [.monday, .wednesday])
        #expect(!form.isFixed(.friday))

        form.day = thisWeek[.monday]
        #expect(form.weekdays == [.monday])
        #expect(form.isFixed(.monday))
    }

    @Test("수정할 때는 시작 날짜의 요일도 뺄 수 있지만, 하나는 골라야 한다")
    func editWeekdays() throws {
        let habit = Habit.starting(thisWeek[.monday], .weekdays([.monday, .friday]))
        let initial = try editForm(habit, on: friday, today: friday)
        var form = initial
        form.toggle(.monday)
        #expect(form.weekdays == [.friday])
        #expect(form.canSave(replacing: initial))
        form.toggle(.friday)
        #expect(form.weekdays.isEmpty)
        #expect(!form.canSave(replacing: initial))
    }

    @Test("요일과 횟수를 오가도 먼저 골랐던 값이 남아 있다")
    func recurrenceKindsKeepValues() {
        var form = filledHabit()
        form.toggle(.sunday)
        form.recurrenceKind = .timesPerWeek
        form.timesPerWeek = 4
        #expect(form.recurrence == .timesPerWeek(4))
        form.recurrenceKind = .weekdays
        #expect(form.recurrence == .weekdays([.friday, .sunday]))
        form.recurrenceKind = .timesPerWeek
        #expect(form.recurrence == .timesPerWeek(4))
    }

    // MARK: - 잔소리 알림

    @Test("알림을 켜면 지금 이후 가장 가까운 5분 단위 시각이 들어간다", arguments: [
        (9, 0, 9, 5), (9, 1, 9, 5), (9, 4, 9, 5), (9, 58, 10, 0), (23, 57, 0, 0)
    ])
    func nextReminder(hour: Int, minute: Int, nextHour: Int, nextMinute: Int) {
        #expect(
            TimeOfDay(hour: hour, minute: minute).nextReminder == TimeOfDay(hour: nextHour, minute: nextMinute)
        )
    }

    @Test("R15 할 일의 알림 시각이 이미 지났으면 한 번도 울리지 않는다고 알려준다")
    func missedTodoReminder() throws {
        let noon = TimeOfDay(hour: 12, minute: 0)
        let initial = ScheduleForm.newTodo(on: friday)
        var form = initial
        #expect(form.missedReminder(replacing: initial, today: friday, time: noon) == nil)
        for (reminder, day, expected) in [
            (TimeOfDay(hour: 11, minute: 55), friday, MissedReminder.always),
            (noon, friday, .always),
            (TimeOfDay(hour: 12, minute: 5), friday, nil),
            (TimeOfDay(hour: 11, minute: 55), thisWeek[.saturday], nil),
            (TimeOfDay(hour: 23, minute: 55), thisWeek[.thursday], .always)
        ] {
            form.reminder = reminder
            form.day = day
            #expect(form.missedReminder(replacing: initial, today: friday, time: noon) == expected)
        }

        // 밤 11시 57분에 켜면 0시가 들어가는데, 오늘 할 일이면 이미 지난 시각이다.
        let night = TimeOfDay(hour: 23, minute: 57)
        form.reminder = night.nextReminder
        form.day = friday
        #expect(form.missedReminder(replacing: initial, today: friday, time: night) == .always)
    }

    @Test("R15 습관의 알림 시각이 이미 지났으면 오늘 할 습관일 때만 오늘은 울리지 않는다고 알려준다")
    func missedHabitReminder() {
        let noon = TimeOfDay(hour: 12, minute: 0)
        func missed(on day: CalendarDay, hour: Int, _ change: (inout ScheduleForm) -> Void = { _ in }) -> MissedReminder? {
            let initial = ScheduleForm.newHabit(on: day)
            var form = initial
            form.reminder = TimeOfDay(hour: hour, minute: 0)
            change(&form)
            return form.missedReminder(replacing: initial, today: friday, time: noon)
        }
        #expect(missed(on: friday, hour: 7) == .today)
        #expect(missed(on: friday, hour: 13) == nil)
        #expect(missed(on: thisWeek[.saturday], hour: 7) == nil)
        // 목요일마다 하는 습관은 오늘(금) 울릴 것이 아니다.
        #expect(missed(on: thisWeek[.thursday], hour: 7) == nil)
        #expect(missed(on: thisWeek[.thursday], hour: 7) { $0.toggle(.friday) } == .today)
        #expect(missed(on: thisWeek[.thursday], hour: 7) { $0.recurrenceKind = .timesPerWeek; $0.timesPerWeek = 3 } == .today)
        #expect(missed(on: friday, hour: 7) { $0.recurrenceKind = .timesPerWeek } == nil)
    }

    @Test("R15 수정할 때는 날짜나 알림 시각을 바꿨을 때만 지난 시각을 알려준다")
    func missedReminderWhenEditing() throws {
        let noon = TimeOfDay(hour: 12, minute: 0)
        let details = ScheduleDetails(title: "물 마시기", timing: "아무때나", reminder: TimeOfDay(hour: 7, minute: 0))
        let habit = Habit(startDay: thisWeek.monday, details: details, recurrence: .weekdays(everyDay))

        let initial = try editForm(habit, on: friday, today: friday)
        var form = initial
        form.title.input = "물 두 잔 마시기"
        #expect(form.missedReminder(replacing: initial, today: friday, time: noon) == nil)
        form.reminder = TimeOfDay(hour: 8, minute: 0)
        #expect(form.missedReminder(replacing: initial, today: friday, time: noon) == .today)

        // 내일부터 바뀌는 수정이면 오늘과 상관없다.
        let later = try editForm(habit, on: thisWeek[.saturday], today: friday)
        form = later
        form.reminder = TimeOfDay(hour: 8, minute: 0)
        #expect(form.missedReminder(replacing: later, today: friday, time: noon) == nil)

        // 아직 시작하지 않은 습관을 오늘 시작하게 옮겼다.
        let upcoming = Habit(startDay: thisWeek.sunday, details: details, recurrence: .weekdays(everyDay))
        let moved = try editForm(upcoming, on: thisWeek.sunday, today: friday)
        form = moved
        form.day = friday
        #expect(form.missedReminder(replacing: moved, today: friday, time: noon) == .today)
    }

    @Test("R6 습관을 수정할 때만 언제부터 바뀌는지 알려준다")
    func changesFrom() throws {
        let habit = Habit.ongoing(.weekdays(everyDay))
        #expect(try editForm(habit, on: thisWeek[.tuesday], today: friday).changesFrom == thisWeek[.tuesday])
        #expect(ScheduleForm.newHabit(on: friday).changesFrom == nil)
        #expect(ScheduleForm.newTodo(on: friday).changesFrom == nil)
        let todo = Todo(day: friday, details: .sample)
        let edit = ScheduleForm(editing: todo.id, in: Schedule(todos: [todo]), on: friday, today: friday)
        #expect(try #require(edit).changesFrom == nil)
    }

    @Test("시각은 기기의 시간대를 따른다")
    func timeOfDayInTimeZone() throws {
        let date = Date(timeIntervalSince1970: 0)
        let seoul = try #require(TimeZone(identifier: "Asia/Seoul"))
        #expect(TimeOfDay(date, in: .gmt) == TimeOfDay(hour: 0, minute: 0))
        #expect(TimeOfDay(date, in: seoul) == TimeOfDay(hour: 9, minute: 0))
    }

    // MARK: - 저장

    @Test("R6 새 할 일과 새 습관은 맨 아래에 붙는다")
    func saveNew() {
        var schedule = Schedule(habits: [.ongoing(.weekdays(everyDay))])
        var todo = ScheduleForm.newTodo(on: friday)
        todo.title.input = " 장보기 "
        todo.timing.input = "퇴근할 때"
        todo.reminder = TimeOfDay(hour: 18, minute: 30)
        #expect(schedule.save(todo) == true)

        var habit = filledHabit()
        habit.recurrenceKind = .timesPerWeek
        habit.timesPerWeek = 3
        #expect(schedule.save(habit) == true)

        let items = schedule.items(on: friday)
        #expect(items.map(\.details.title) == ["물 마시기", "장보기", "물 마시기"])
        #expect(items[1].details == ScheduleDetails(
            title: "장보기", timing: "퇴근할 때", reminder: TimeOfDay(hour: 18, minute: 30)
        ))
        #expect(items[1].kind == .todo)
        #expect(items[2].kind == .habit(.timesPerWeek(3)))
        #expect(schedule.items(on: thisWeek[.thursday]).count == 1)
    }

    @Test("덜 채운 값은 저장하지 않는다")
    func saveIncomplete() {
        var schedule = Schedule()
        #expect(schedule.save(.newTodo(on: friday)) == false)
        #expect(schedule.save(.newHabit(on: friday, title: "물 마시기")) == false)
        #expect(schedule == Schedule())
    }

    @Test("R6 할 일을 수정하면 날짜까지 바뀌고, 완료한 것은 그대로다")
    func saveTodo() throws {
        let todo = Todo(day: friday, details: .sample, status: .completed)
        var schedule = Schedule(todos: [todo])
        let initial = try #require(ScheduleForm(editing: todo.id, in: schedule, on: friday, today: friday))
        var form = initial
        #expect(form.canChangeDay)
        form.day = thisWeek[.sunday]
        #expect(form.canSave(replacing: initial))
        form.title.input = "장보기"
        #expect(schedule.save(form) == true)
        #expect(schedule.items(on: friday).isEmpty)
        #expect(schedule.items(on: thisWeek[.sunday]).map(\.details.title) == ["장보기"])
        #expect(schedule.items(on: thisWeek[.sunday]).map(\.status) == [.completed])
    }

    @Test("R6 습관을 수정하면 보고 있던 날짜부터 바뀌고, 이미 시작했으면 시작 날짜를 바꿀 수 없다")
    func saveHabit() throws {
        let habit = Habit.ongoing(.weekdays(everyDay))
        var schedule = Schedule(habits: [habit])
        var form = try editForm(habit, on: thisWeek[.wednesday], today: friday)
        #expect(!form.canChangeDay)
        #expect(form.day == habit.startDay)

        form.title.input = "물 두 잔 마시기"
        #expect(schedule.save(form) == true)
        #expect(schedule.items(on: thisWeek[.tuesday]).map(\.details.title) == ["물 마시기"])
        #expect(schedule.items(on: thisWeek[.wednesday]).map(\.details.title) == ["물 두 잔 마시기"])

        let before = schedule
        form.day = friday
        #expect(schedule.save(form) == false)
        #expect(schedule == before)
    }

    @Test("R6 오늘 시작한 습관은 이미 시작한 것이고, 내일 시작할 습관은 아직이다")
    func canChangeStartDay() throws {
        let habit = Habit.starting(friday, .weekdays(everyDay))
        #expect(try !editForm(habit, on: friday, today: friday).canChangeDay)
        #expect(try editForm(habit, on: friday, today: thisWeek[.thursday]).canChangeDay)
    }

    @Test("R6 아직 시작하지 않은 습관은 시작 날짜와 내용을 함께 바꿀 수 있다", arguments: [
        Weekday.wednesday, .saturday
    ])
    func saveStartDay(weekday: Weekday) throws {
        let habit = Habit.starting(friday, .weekdays(everyDay))
        var schedule = Schedule(habits: [habit])
        var form = try editForm(habit, on: friday, today: thisWeek[.tuesday])
        #expect(form.canChangeDay)
        form.day = thisWeek[weekday]
        form.title.input = "물 두 잔 마시기"
        #expect(schedule.save(form) == true)

        let days = thisWeek.days.filter { !schedule.items(on: $0).isEmpty }
        #expect(days == thisWeek.days.filter { $0 >= thisWeek[weekday] })
        #expect(schedule.items(on: thisWeek[weekday]).map(\.details.title) == ["물 두 잔 마시기"])
    }

    @Test("R6 시작 날짜만 바꾸면 뒤 날짜에 해 둔 수정은 그대로다")
    func saveOnlyStartDay() throws {
        var habit = Habit.starting(thisWeek[.wednesday], .weekdays(everyDay))
        let renamed = ScheduleDetails(title: "물 두 잔 마시기", timing: "오후", reminder: nil)
        habit.edit(from: thisWeek[.sunday], details: renamed, recurrence: .weekdays(everyDay))
        var schedule = Schedule(habits: [habit])
        var form = try editForm(habit, on: thisWeek[.wednesday], today: thisWeek[.monday])
        form.day = thisWeek[.thursday]
        #expect(schedule.save(form) == true)
        #expect(schedule.items(on: thisWeek[.wednesday]).isEmpty)
        #expect(schedule.items(on: thisWeek[.thursday]).map(\.details) == [.sample])
        #expect(schedule.items(on: thisWeek[.sunday]).map(\.details) == [renamed])
    }

    @Test("저장하면 그 날짜를 보여주고, 날짜를 바꾸지 않은 수정이면 보고 있던 날짜 그대로다")
    func dayToShow() throws {
        let nextMonday = friday.adding(days: 3)
        for newForm in [ScheduleForm.newTodo(on: friday), .newHabit(on: friday)] {
            var form = newForm
            #expect(form.dayToShow(replacing: newForm) == friday)
            form.day = nextMonday
            #expect(form.dayToShow(replacing: newForm) == nextMonday)
        }

        let initial = try editForm(.starting(nextMonday, .timesPerWeek(3)), on: nextMonday, today: friday)
        var form = initial
        form.title.input = "물 두 잔"
        #expect(form.dayToShow(replacing: initial) == nil)
        form.day = nextMonday.adding(days: 1)
        #expect(form.dayToShow(replacing: initial) == nextMonday.adding(days: 1))
    }

    @Test("그날 보이지 않거나 없는 일정은 수정할 수 없다")
    func editInvisible() {
        let habit = Habit.ongoing(.weekdays([.monday]))
        let schedule = Schedule(habits: [habit])
        #expect(ScheduleForm(editing: habit.id, in: schedule, on: friday, today: friday) == nil)
        #expect(ScheduleForm(editing: UUID(), in: schedule, on: friday, today: friday) == nil)
    }

    @Test("저장한 값을 다시 열면 그대로 채워져 있다")
    func reopen() throws {
        var new = filledHabit()
        new.recurrenceKind = .timesPerWeek
        new.timesPerWeek = 5
        new.reminder = TimeOfDay(hour: 7, minute: 35)
        var schedule = Schedule()
        schedule.save(new)

        let id = try #require(schedule.habits.first?.id)
        let form = try #require(ScheduleForm(editing: id, in: schedule, on: friday, today: friday))
        #expect(form.title.input == "물 마시기")
        #expect(form.timing.input == "아무때나")
        #expect(form.day == friday)
        #expect(form.recurrence == .timesPerWeek(5))
        #expect(form.reminder == TimeOfDay(hour: 7, minute: 35))
    }
}
