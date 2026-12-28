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

        book.settle(schedule, installedOn: thisWeek.monday, today: thisWeek.sunday)
        #expect(book.news(on: thisWeek.sunday).lastWeek == nil)
        #expect(book.grade(of: thisWeek) == nil)

        book.settle(schedule, installedOn: thisWeek.monday, today: thisWeek.next.monday)
        #expect(book.news(on: thisWeek.next.monday).lastWeek == .su)
        #expect(book.grade(of: thisWeek) == .su)
    }

    @Test("R10 팝업은 볼 때까지 남아 있고, 보고 나면 다시 나오지 않는다")
    func popupOnlyOnce() {
        var book = GradeBook()
        let today = thisWeek.next.monday
        book.settle(perfectWeeks(1), installedOn: thisWeek.monday, today: today)
        book.settle(perfectWeeks(1), installedOn: thisWeek.monday, today: today.adding(days: 1))
        #expect(book.news(on: today.adding(days: 1)).lastWeek == .su)

        book.markNewsSeen()
        book.settle(perfectWeeks(1), installedOn: thisWeek.monday, today: today.adding(days: 2))
        #expect(book.news(on: today.adding(days: 2)).lastWeek == nil)
    }

    @Test("R10 못 본 팝업도 한 주가 더 지나면 보여주지 않는다")
    func oldPopupExpires() {
        var book = GradeBook()
        let todo = Todo(day: thisWeek.monday, details: .sample, status: .completed)
        let schedule = Schedule(todos: [todo])
        book.settle(schedule, installedOn: thisWeek.monday, today: thisWeek.next.monday)
        #expect(book.news(on: thisWeek.next.sunday).lastWeek == .su)

        book.settle(schedule, installedOn: thisWeek.monday, today: thisWeek.next.next.monday)
        #expect(book.news(on: thisWeek.next.next.monday).lastWeek == nil)
    }

    @Test("R10 밀린 주의 등급을 모두 정하고, 팝업은 바로 지난주 것만 보여준다")
    func settlesEveryMissedWeek() {
        var book = GradeBook()
        // 첫 주는 모두 지키고 둘째, 셋째 주에는 앱을 열지 않았다.
        let today = thisWeek.next.next.next.monday
        book.settle(perfectWeeks(1), installedOn: thisWeek.monday, today: today)

        #expect(book.grade(of: thisWeek) == .su)
        #expect(book.grade(of: thisWeek.next) == .ga)
        #expect(book.grade(of: thisWeek.next.next) == .ga)
        #expect(book.news(on: today).lastWeek == .ga)
    }

    @Test("R10 지난주 등급이 없으면 팝업을 보여주지 않는다")
    func noPopupWithoutGrade() {
        var book = GradeBook()
        let todo = Todo(day: thisWeek.monday, details: .sample, status: .completed)
        let today = thisWeek.next.next.monday
        book.settle(Schedule(todos: [todo]), installedOn: thisWeek.monday, today: today)
        #expect(book.grade(of: thisWeek) == .su)
        #expect(book.grade(of: thisWeek.next) == nil)
        #expect(book.news(on: today).lastWeek == nil)
    }

    @Test("R10 일정이 없던 주는 등급 없음으로 정해지고, 나중에 지난 날짜로 습관을 만들어도 등급이 생기지 않는다")
    func pastHabitDoesNotGradeSettledWeek() {
        var book = GradeBook()
        let monday = thisWeek.next.monday
        book.settle(Schedule(), installedOn: thisWeek.monday, today: monday)

        let habit = Habit(startDay: thisWeek.monday, details: .sample, recurrence: .weekdays(everyDay))
        book.settle(Schedule(habits: [habit]), installedOn: thisWeek.monday, today: monday)
        #expect(book.grade(of: thisWeek) == nil)
        #expect(book.news(on: monday).lastWeek == nil)

        // 그다음 주부터는 등급이 나온다.
        let nextMonday = thisWeek.next.next.monday
        book.settle(Schedule(habits: [habit]), installedOn: thisWeek.monday, today: nextMonday)
        #expect(book.grade(of: thisWeek) == nil)
        #expect(book.news(on: nextMonday).lastWeek == .ga)
    }

    @Test("R10 기기 날짜를 앞으로 돌렸다 되돌려도, 일정이 없던 앞날의 주는 그 주가 끝난 뒤에 등급을 정한다")
    func ungradedWeekFromWrongDate() {
        var book = GradeBook()
        book.settle(Schedule(), installedOn: thisWeek.monday, today: thisWeek.next.next.next.monday)

        let schedule = perfectWeeks(2)
        book.settle(schedule, installedOn: thisWeek.monday, today: thisWeek[.friday])
        #expect(book.grades.isEmpty)
        book.settle(schedule, installedOn: thisWeek.monday, today: thisWeek.next.next.monday)
        #expect(book.grades == [thisWeek.monday: .su, thisWeek.next.monday: .su])
    }

    @Test("R10 기기 날짜를 앞으로 돌렸다 되돌리면, 아직 끝나지 않은 주의 등급은 버리고 그 주가 끝난 뒤에 다시 정한다")
    func gradeFromWrongDate() {
        var book = GradeBook()
        // 첫 주만 지킨 채 기기 날짜를 두 달 뒤로 돌렸다.
        book.settle(perfectWeeks(1), installedOn: thisWeek.monday, today: thisWeek.monday.adding(days: 63))
        #expect(book.grades.count == 9)
        #expect(book.grade(of: thisWeek.next) == .ga)

        // 둘째 주 금요일로 되돌아와서 그 주도 모두 지켰다.
        let schedule = perfectWeeks(2)
        let friday = thisWeek.next[.friday]
        book.settle(schedule, installedOn: thisWeek.monday, today: friday)
        #expect(book.grades == [thisWeek.monday: .su])
        #expect(book.news(on: friday).lastWeek == .su)

        let nextMonday = thisWeek.next.next.monday
        book.settle(schedule, installedOn: thisWeek.monday, today: nextMonday)
        #expect(book.grades == [thisWeek.monday: .su, thisWeek.next.monday: .su])
        #expect(book.news(on: nextMonday).lastWeek == .su)
    }

    @Test("R10 한 번 정한 등급은 기록을 고쳐도 바뀌지 않는다")
    func settledGradeDoesNotChange() {
        var book = GradeBook()
        var schedule = perfectWeeks(1)
        let today = thisWeek.next.monday
        book.settle(schedule, installedOn: thisWeek.monday, today: today)

        let habitID = schedule.habits[0].id
        for day in thisWeek.days { schedule.setCompleted(false, habitID, on: day) }
        book.settle(schedule, installedOn: thisWeek.monday, today: today)
        #expect(schedule.result(of: thisWeek)?.grade == .ga)
        #expect(book.grade(of: thisWeek) == .su)
    }

    @Test("R10 설치하기 전 날짜는 성적에 넣지 않는다")
    func ignoresDaysBeforeInstall() {
        var book = GradeBook()
        let habit = Habit.ongoing(.weekdays(everyDay), completed: [.friday, .saturday, .sunday])
        book.settle(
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
            book.settle(schedule, installedOn: thisWeek.monday, today: today)
            announced.append(book.news(on: today).newAward)
            book.markNewsSeen()
        }
        #expect(announced == [nil, nil, nil, nil, .neighborhood, nil])
    }

    @Test("R11 못 본 새 상장은 볼 때까지 남아 있다")
    func unseenAward() {
        var book = GradeBook()
        for week in 1...6 {
            book.settle(perfectWeeks(6), installedOn: thisWeek.monday, today: thisWeek.monday.adding(days: week * 7))
            if week < 5 { book.markNewsSeen() }
        }
        #expect(book.news(on: thisWeek.monday.adding(days: 6 * 7)).newAward == .neighborhood)
    }
}
