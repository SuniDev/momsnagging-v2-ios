import Testing
@testable import Domain

@Suite("반복")
struct HabitRecurrenceTests {
    @Test("R2 요일 습관은 시작 날짜부터 고른 요일에만 보인다")
    func weekdayHabit() {
        let habit = Habit.starting(thisWeek[.wednesday], .weekdays([.monday, .wednesday, .friday]))

        #expect(thisWeek.days.filter(habit.isScheduled) == [thisWeek[.wednesday], thisWeek[.friday]])
        #expect(thisWeek.next.days.filter(habit.isScheduled).map(\.weekday) == [.monday, .wednesday, .friday])
    }

    @Test("R2 N회 습관은 시작 날짜부터 매일 보이고, 목표를 채운 뒤에도 보인다")
    func timesPerWeekHabit() {
        let habit = Habit.starting(thisWeek[.tuesday], .timesPerWeek(2), completed: [.tuesday, .wednesday])

        #expect(!habit.isScheduled(on: thisWeek[.monday]))
        #expect(thisWeek.days.dropFirst().allSatisfy(habit.isScheduled))
    }

    @Test("R2 습관은 끝나는 날 없이 반복한다", arguments: [Recurrence.weekdays([.thursday]), .timesPerWeek(3)])
    func neverEnds(recurrence: Recurrence) throws {
        let tenYearsLater = try #require(CalendarDay(year: 2036, month: 12, day: 25))
        #expect(tenYearsLater.weekday == .thursday)
        #expect(Habit.ongoing(recurrence).isScheduled(on: tenYearsLater))
    }

    @Test("R2 N회 습관을 주 중간에 시작하면 첫 주 목표는 남은 날 수를 넘지 않는다", arguments: [
        (Weekday.monday, 5, 5), (.wednesday, 5, 5), (.friday, 5, 3), (.sunday, 5, 1), (.friday, 2, 2)
    ])
    func firstWeekGoal(start: Weekday, goal: Int, expected: Int) {
        let habit = Habit.starting(thisWeek[start], .timesPerWeek(goal))
        #expect(habit.weeklyGoal(on: thisWeek[.sunday]) == expected)
        #expect(habit.weeklyGoal(on: thisWeek.next[.monday]) == goal)
    }

    @Test("R2 요일은 1~7개, 횟수는 1~6번만 고를 수 있다")
    func validRecurrence() {
        #expect(!Recurrence.weekdays([]).isValid)
        #expect(Recurrence.weekdays([.sunday]).isValid)
        #expect(Recurrence.weekdays(everyDay).isValid)
        #expect((0...7).filter { Recurrence.timesPerWeek($0).isValid } == [1, 2, 3, 4, 5, 6])
    }
}

@Suite("상태")
struct HabitStatusTests {
    @Test("R3 체크박스는 안 함과 완료 사이만 바꾼다")
    func checkbox() {
        var habit = Habit.ongoing(.timesPerWeek(3))
        let day = thisWeek[.monday]

        #expect(habit.setCompleted(true, on: day) == true)
        #expect(habit.status(on: day) == .completed)
        #expect(habit.setCompleted(false, on: day) == true)
        #expect(habit.status(on: day) == .pending)
    }

    @Test("R3 건너뛴 습관은 취소해야 체크할 수 있다")
    func skippedNeedsCancel() {
        var habit = Habit.ongoing(.timesPerWeek(3))
        let day = thisWeek[.monday]

        #expect(habit.skip(on: day, today: day) == true)
        #expect(habit.setCompleted(true, on: day) == false)
        #expect(habit.status(on: day) == .skipped)

        #expect(habit.cancelSkip(on: day) == true)
        #expect(habit.status(on: day) == .pending)
        #expect(habit.cancelSkip(on: day) == false)
    }

    @Test("R3 완료한 습관은 체크를 풀어야 건너뛸 수 있다")
    func completedCannotSkip() {
        var habit = Habit.ongoing(.timesPerWeek(1), completed: [.monday])
        #expect(habit.skip(on: thisWeek[.monday], today: thisWeek[.monday]) == false)
        #expect(habit.status(on: thisWeek[.monday]) == .completed)
    }

    @Test("R3 요일 습관은 건너뛸 수 없다")
    func weekdayHabitCannotSkip() {
        var habit = Habit.ongoing(.weekdays(everyDay))
        #expect(habit.remainingSkips(on: thisWeek[.monday], today: thisWeek[.monday]) == 0)
        #expect(habit.skip(on: thisWeek[.monday], today: thisWeek[.monday]) == false)
    }

    @Test("R3 보이지 않는 날에는 상태가 없고 체크할 수 없다")
    func notScheduled() {
        var habit = Habit.ongoing(.weekdays([.monday]))
        #expect(habit.status(on: thisWeek[.tuesday]) == nil)
        #expect(habit.setCompleted(true, on: thisWeek[.tuesday]) == false)
    }
}

@Suite("건너뜀")
struct SkipTests {
    @Test("R5 남은 건너뜀", arguments: [
        (Weekday.monday, 3, [Weekday](), 4),
        (.monday, 6, [], 1),
        (.tuesday, 6, [], 0),
        (.wednesday, 5, [], 0),
        (.wednesday, 5, [.monday, .tuesday], 2),
        (.friday, 3, [], 0),
        (.friday, 3, [.monday], 1),
        // 미리 정한 날이 있을 때
        (.monday, 6, [.monday], 1),
        (.wednesday, 5, [.monday, .tuesday, .thursday], 2)
    ])
    func remainingSkips(today: Weekday, goal: Int, completed: [Weekday], expected: Int) {
        let habit = Habit.ongoing(.timesPerWeek(goal), completed: Set(completed))
        #expect(habit.remainingSkips(on: thisWeek[today], today: thisWeek[today]) == expected)
    }

    @Test("R5 미리 건너뛴 날은 남은 날에서 빠진다")
    func skippedInAdvance() {
        let monday = thisWeek[.monday]
        var habit = Habit.ongoing(.timesPerWeek(6), completed: [.monday])

        #expect(habit.skip(on: thisWeek[.wednesday], today: monday) == true)
        #expect(habit.remainingSkips(on: thisWeek[.thursday], today: monday) == 0)
        #expect(habit.skip(on: thisWeek[.thursday], today: monday) == false)
    }

    @Test("R5 목표를 넘겨 완료해도 남은 날보다 많이 건너뛸 수 없다")
    func moreThanGoal() {
        let habit = Habit.ongoing(.timesPerWeek(1), completed: [.monday, .tuesday, .wednesday])
        #expect(habit.remainingSkips(on: thisWeek[.saturday], today: thisWeek[.saturday]) == 2)
    }

    @Test("R5 지난 날짜는 그 날짜부터 센다")
    func pastDay() {
        let habit = Habit.ongoing(.timesPerWeek(6))
        #expect(habit.remainingSkips(on: thisWeek[.monday], today: thisWeek[.sunday]) == 1)
    }

    @Test("R5 다음 주는 다시 처음부터 센다")
    func resetsEveryWeek() {
        var habit = Habit.ongoing(.timesPerWeek(6))
        let monday = thisWeek[.monday]
        #expect(habit.skip(on: monday, today: monday) == true)
        #expect(habit.remainingSkips(on: thisWeek[.tuesday], today: monday) == 0)
        #expect(habit.remainingSkips(on: thisWeek.next[.tuesday], today: monday) == 1)
    }
}
