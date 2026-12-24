import Testing
@testable import Domain

@Suite("통계")
struct StatisticsTests {
    @Test("R12 설치한 날이 1일이다")
    func daysTogether() {
        let installed = thisWeek.monday
        #expect(Statistics(Schedule(), installedOn: installed, today: installed, diaryDays: []).daysTogether == 1)
        #expect(Statistics(Schedule(), installedOn: installed, today: thisWeek.sunday, diaryDays: []).daysTogether == 7)
    }

    @Test("R12 기기 날짜를 설치한 날보다 앞으로 돌려도 멈추지 않는다")
    func clockMovedBack() {
        let statistics = Statistics(
            Schedule(habits: [.ongoing(.weekdays(everyDay))]),
            installedOn: thisWeek.sunday, today: thisWeek.monday, diaryDays: []
        )
        #expect(statistics.daysTogether == 1)
        #expect(statistics.averagePercent == nil)
    }

    @Test("R12 설치한 날부터 오늘까지만 센다")
    func countsFromInstallToToday() {
        // 화요일에 설치했고 오늘은 금요일이다.
        let schedule = Schedule(
            todos: [
                Todo(day: thisWeek[.monday], details: .sample, status: .completed),
                Todo(day: thisWeek[.wednesday], details: .sample, status: .completed),
                Todo(day: thisWeek[.thursday], details: .sample),
                Todo(day: thisWeek[.saturday], details: .sample, status: .completed)
            ],
            habits: [.ongoing(.weekdays(everyDay), completed: [.monday, .tuesday, .wednesday, .thursday, .saturday])]
        )
        let statistics = Statistics(
            schedule, installedOn: thisWeek[.tuesday], today: thisWeek[.friday],
            diaryDays: [thisWeek[.monday], thisWeek[.tuesday], thisWeek[.friday], thisWeek[.saturday]]
        )

        #expect(statistics.daysTogether == 4)
        #expect(statistics.fullDays == 2)          // 화, 수
        #expect(statistics.partialDays == 1)       // 목
        #expect(statistics.completedHabits == 3)   // 화, 수, 목
        #expect(statistics.completedTodos == 1)    // 수
        #expect(statistics.diaries == 2)           // 화, 금
        #expect(statistics.averagePercent == 67)   // 4 ÷ 6
    }

    @Test("R12 해야 했던 일정이 없으면 평균 수행률이 없다")
    func noAverage() {
        let statistics = Statistics(
            Schedule(), installedOn: thisWeek.monday, today: thisWeek.sunday, diaryDays: []
        )
        #expect(statistics.averagePercent == nil)
    }

    @Test("R6 R12 습관을 삭제해도 그 전 통계는 그대로다")
    func deletedHabitStillCounts() {
        var habit = Habit.ongoing(.weekdays(everyDay), completed: [.monday, .tuesday])
        habit.delete(from: thisWeek[.wednesday])
        let statistics = Statistics(
            Schedule(habits: [habit]), installedOn: thisWeek.monday, today: thisWeek.sunday, diaryDays: []
        )
        #expect(statistics.completedHabits == 2)
        #expect(statistics.fullDays == 2)
        #expect(statistics.averagePercent == 100)
    }

    @Test("R12 한 주는 그 주 목요일이 있는 달에 속한다")
    func weeksOfMonth() throws {
        // 2026년 12월 31일은 목요일이라 그 주는 12월이다.
        let december = Week.weeks(year: 2026, month: 12)
        #expect(december.count == 5)
        #expect(december.first?.monday == CalendarDay(year: 2026, month: 11, day: 30))
        #expect(december.last?.monday == CalendarDay(year: 2026, month: 12, day: 28))

        let january = Week.weeks(year: 2027, month: 1)
        #expect(january.count == 4)
        #expect(january.first?.monday == CalendarDay(year: 2027, month: 1, day: 4))
    }

    @Test("R12 모든 주는 정확히 한 달에만 속한다")
    func everyWeekBelongsToOneMonth() throws {
        let weeks = (2026...2030).flatMap { year in (1...12).flatMap { Week.weeks(year: year, month: $0) } }
        let gaps = zip(weeks, weeks.dropFirst()).count { $0.next != $1 }
        #expect(gaps == 0)
        #expect(Set(weeks).count == weeks.count)
    }
}
