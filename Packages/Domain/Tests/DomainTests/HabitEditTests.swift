import Testing
@testable import Domain

@Suite("습관 수정과 삭제")
struct HabitEditTests {
    private let renamed = ScheduleDetails(title: "물 두 잔 마시기", timing: "오후", reminder: nil)

    @Test("R6 수정하면 보고 있던 날짜부터 바뀌고, 그 전 이름과 기록은 그대로다")
    func editKeepsPast() {
        var habit = Habit.ongoing(.weekdays(everyDay), completed: [.monday, .tuesday])
        #expect(habit.edit(from: thisWeek[.wednesday], details: renamed, recurrence: .weekdays([.wednesday, .friday])) == true)

        #expect(habit.details(on: thisWeek[.tuesday]) == .sample)
        #expect(habit.details(on: thisWeek[.wednesday]) == renamed)
        #expect(habit.status(on: thisWeek[.monday]) == .completed)
        #expect(habit.isScheduled(on: thisWeek[.tuesday]))
        #expect(!habit.isScheduled(on: thisWeek[.thursday]))
        #expect(thisWeek.next.days.filter(habit.isScheduled).map(\.weekday) == [.wednesday, .friday])
    }

    @Test("R6 앞 날짜에서 다시 수정하면 뒤에 했던 수정을 덮는다")
    func laterEditIsReplaced() {
        var habit = Habit.ongoing(.weekdays(everyDay))
        habit.edit(from: thisWeek[.friday], details: renamed, recurrence: .weekdays([.friday]))
        habit.edit(from: thisWeek[.tuesday], details: .sample, recurrence: .weekdays([.tuesday, .saturday]))

        #expect(thisWeek.days.filter(habit.isScheduled) == [
            thisWeek[.monday], thisWeek[.tuesday], thisWeek[.saturday]
        ])
        #expect(habit.details(on: thisWeek[.saturday]) == .sample)
        #expect(habit.plans.map(\.startDay) == [habit.startDay, thisWeek[.tuesday]])
    }

    @Test("R6 보이지 않는 날짜나 잘못된 주기로는 수정할 수 없다")
    func invalidEdit() {
        let original = Habit.ongoing(.weekdays([.monday]))
        var habit = original
        #expect(habit.edit(from: thisWeek[.tuesday], details: renamed, recurrence: .weekdays([.tuesday])) == false)
        #expect(habit.edit(from: thisWeek[.monday], details: renamed, recurrence: .weekdays([])) == false)
        #expect(habit == original)
    }

    @Test("R6 N회 습관의 목표를 바꾸면 그 주 목표부터 바뀌고, 완료한 횟수는 남는다")
    func editGoal() {
        var habit = Habit.ongoing(.timesPerWeek(5), completed: [.monday, .tuesday])
        habit.edit(from: thisWeek[.wednesday], details: .sample, recurrence: .timesPerWeek(3))

        #expect(habit.weeklyGoal(on: thisWeek[.monday]) == 3)
        #expect(habit.weeklyGoal(on: thisWeek[.wednesday]) == 3)
        #expect(habit.remainingSkips(on: thisWeek[.wednesday], today: thisWeek[.wednesday]) == 4)

        let lastWeek = Week(containing: thisWeek[.monday].adding(days: -1))
        #expect(habit.weeklyGoal(on: lastWeek[.sunday]) == 5)
    }

    @Test("R6 요일 습관을 N회 습관으로 바꾸면 그날부터 새로 센다")
    func weekdaysToTimesPerWeek() {
        var habit = Habit.ongoing(.weekdays(everyDay), completed: [.monday, .tuesday])
        habit.edit(from: thisWeek[.friday], details: .sample, recurrence: .timesPerWeek(5))

        #expect(habit.weeklyGoal(on: thisWeek[.thursday]) == nil)
        #expect(habit.weeklyGoal(on: thisWeek[.friday]) == 3)
        #expect(habit.remainingSkips(on: thisWeek[.friday], today: thisWeek[.friday]) == 0)
        #expect(Schedule(habits: [habit]).percents() == [100, 100, 0, 0, 0, 0, 0])
    }

    @Test("R6 N회 습관을 요일 습관으로 바꿔도 그 전 날짜의 성적은 그대로다")
    func timesPerWeekToWeekdays() {
        var habit = Habit.ongoing(.timesPerWeek(3), completed: [.monday])
        let before = Schedule(habits: [habit]).percents()
        habit.edit(from: thisWeek[.wednesday], details: .sample, recurrence: .weekdays([.friday]))
        let after = Schedule(habits: [habit]).percents()

        #expect(after[0..<2] == before[0..<2])
        #expect(after[2...] == [nil, nil, 0, nil, nil])
    }

    @Test("R6 시작 날짜는 시작하기 전에만 바꿀 수 있다")
    func changeStartDay() {
        let today = thisWeek[.tuesday]
        var notStarted = Habit.starting(thisWeek[.thursday], .weekdays(everyDay))
        #expect(notStarted.changeStartDay(to: thisWeek[.wednesday], today: today) == true)
        #expect(notStarted.startDay == thisWeek[.wednesday])
        #expect(notStarted.isScheduled(on: thisWeek[.wednesday]))
        #expect(notStarted.changeStartDay(to: thisWeek[.saturday], today: today) == true)
        #expect(!notStarted.isScheduled(on: thisWeek[.friday]))

        var startsToday = Habit.starting(today, .weekdays(everyDay))
        #expect(startsToday.changeStartDay(to: thisWeek[.friday], today: today) == false)
        #expect(startsToday.startDay == today)
    }

    @Test("R6 시작 날짜를 삭제한 날짜 뒤로 옮기면 새 시작 날짜부터 다시 보인다")
    func changeStartDayPastDeletion() {
        var habit = Habit.starting(thisWeek[.wednesday], .weekdays(everyDay))
        habit.delete(from: thisWeek[.friday])
        #expect(habit.changeStartDay(to: thisWeek[.thursday], today: thisWeek[.monday]) == true)
        #expect(thisWeek.days.filter(habit.isScheduled) == [thisWeek[.thursday]])
        #expect(habit.changeStartDay(to: thisWeek[.saturday], today: thisWeek[.monday]) == true)
        #expect(thisWeek.days.filter(habit.isScheduled) == [thisWeek[.saturday], thisWeek[.sunday]])
    }

    @Test("R6 삭제하면 보고 있던 날짜부터 사라지고, 그 전 기록과 성적은 그대로다", arguments: [
        Recurrence.weekdays(everyDay), .timesPerWeek(6), .timesPerWeek(3)
    ])
    func delete(recurrence: Recurrence) {
        var habit = Habit.ongoing(recurrence, completed: [.monday, .wednesday])
        let before = Schedule(habits: [habit]).percents()
        habit.delete(from: thisWeek[.thursday])
        let after = Schedule(habits: [habit]).percents()

        #expect(after[0..<3] == before[0..<3])
        #expect(after[3...].allSatisfy { $0 == nil })
        #expect(habit.status(on: thisWeek[.monday]) == .completed)
        #expect(!habit.isScheduled(on: thisWeek[.thursday]))
        #expect(!habit.isScheduled(on: thisWeek.next[.monday]))
    }
}
