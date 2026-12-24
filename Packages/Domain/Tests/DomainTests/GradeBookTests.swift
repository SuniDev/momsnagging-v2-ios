import Testing
@testable import Domain

@Suite("성적표와 상장")
struct GradeBookTests {
    /// 월요일부터 `count`주 동안 매일 습관을 모두 지킨 일정
    private func perfectWeeks(_ count: Int, from week: Week = thisWeek) -> Schedule {
        var habit = Habit(startDay: week.monday, details: .sample, recurrence: .weekdays(everyDay))
        for offset in 0..<(count * 7) {
            habit.setCompleted(true, on: week.monday.adding(days: offset))
        }
        return Schedule(habits: [habit])
    }

    @Test("R10 한 주가 끝나야 등급이 정해진다")
    func settlesAfterWeekEnds() {
        var book = GradeBook()
        let schedule = perfectWeeks(1)

        let onSunday = book.settle(schedule, installedOn: thisWeek.monday, today: thisWeek.sunday)
        #expect(onSunday.lastWeek == nil)
        #expect(book.grade(of: thisWeek) == nil)

        let onMonday = book.settle(schedule, installedOn: thisWeek.monday, today: thisWeek.next.monday)
        #expect(onMonday.lastWeek?.grade == .su)
        #expect(book.grade(of: thisWeek) == .su)
    }

    @Test("R10 팝업은 한 번만 보여준다")
    func popupOnlyOnce() {
        var book = GradeBook()
        let today = thisWeek.next.monday
        _ = book.settle(perfectWeeks(1), installedOn: thisWeek.monday, today: today)
        let second = book.settle(perfectWeeks(1), installedOn: thisWeek.monday, today: today.adding(days: 1))
        #expect(second.lastWeek == nil)
    }

    @Test("R10 밀린 주의 등급을 모두 정하고, 팝업은 바로 지난주 것만 보여준다")
    func settlesEveryMissedWeek() {
        var book = GradeBook()
        // 첫 주는 모두 지키고 둘째, 셋째 주에는 앱을 열지 않았다.
        let today = thisWeek.next.next.next.monday
        let settlement = book.settle(perfectWeeks(1), installedOn: thisWeek.monday, today: today)

        #expect(book.grade(of: thisWeek) == .su)
        #expect(book.grade(of: thisWeek.next) == .ga)
        #expect(book.grade(of: thisWeek.next.next) == .ga)
        #expect(settlement.lastWeek?.grade == .ga)
    }

    @Test("R10 지난주 등급이 없으면 팝업을 보여주지 않는다")
    func noPopupWithoutGrade() {
        var book = GradeBook()
        let todo = Todo(day: thisWeek.monday, details: .sample, status: .completed)
        let settlement = book.settle(
            Schedule(todos: [todo]), installedOn: thisWeek.monday, today: thisWeek.next.next.monday
        )
        #expect(book.grade(of: thisWeek) == .su)
        #expect(book.grade(of: thisWeek.next) == nil)
        #expect(settlement.lastWeek == nil)
    }

    @Test("R10 한 번 정한 등급은 기록을 고쳐도 바뀌지 않는다")
    func settledGradeDoesNotChange() {
        var book = GradeBook()
        var schedule = perfectWeeks(1)
        let today = thisWeek.next.monday
        _ = book.settle(schedule, installedOn: thisWeek.monday, today: today)

        let habitID = schedule.habits[0].id
        for day in thisWeek.days { schedule.setCompleted(false, habitID, on: day) }
        _ = book.settle(schedule, installedOn: thisWeek.monday, today: today)
        #expect(schedule.result(of: thisWeek)?.grade == .ga)
        #expect(book.grade(of: thisWeek) == .su)
    }

    @Test("R10 설치하기 전 날짜는 성적에 넣지 않는다")
    func ignoresDaysBeforeInstall() {
        var book = GradeBook()
        let habit = Habit.ongoing(.weekdays(everyDay), completed: [.friday, .saturday, .sunday])
        _ = book.settle(
            Schedule(habits: [habit]), installedOn: thisWeek[.friday], today: thisWeek.next.monday
        )
        #expect(book.grades == [thisWeek.monday: .su])
    }

    @Test("R11 상장은 수의 개수로 정한다", arguments: [
        (0, [Award]()), (4, []), (5, [.neighborhood]), (9, [.neighborhood]), (10, [.neighborhood, .nation]),
        (29, [.neighborhood, .nation]), (30, [.neighborhood, .nation, .earth]),
        (49, [.neighborhood, .nation, .earth]), (50, Award.allCases), (51, Award.allCases)
    ])
    func awards(count: Int, expected: [Award]) {
        #expect(Award.earned(byGradeCount: count) == expected)
    }

    @Test("R11 수가 아닌 등급은 세지 않는다")
    func onlySuCounts() {
        let mondays = (0..<10).map { thisWeek.monday.adding(days: $0 * 7) }
        let grades: [WeeklyGrade] = [.su, .woo, .su, .mi, .su, .yang, .su, .ga, .woo, .su]
        #expect(GradeBook(grades: Dictionary(uniqueKeysWithValues: zip(mondays, grades))).awards == [.neighborhood])
    }

    @Test("R11 다섯 번째 수를 받은 주에만 새 상장을 알린다")
    func newAward() {
        var book = GradeBook()
        let schedule = perfectWeeks(6)
        var announced: [Award?] = []
        for week in 1...6 {
            let today = thisWeek.monday.adding(days: week * 7)
            announced.append(book.settle(schedule, installedOn: thisWeek.monday, today: today).newAward)
        }
        #expect(announced == [nil, nil, nil, nil, .neighborhood, nil])
    }
}
