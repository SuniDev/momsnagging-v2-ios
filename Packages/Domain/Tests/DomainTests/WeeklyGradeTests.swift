import Testing
@testable import Domain

@Suite("하루 수행률과 주간 평가")
struct WeeklyGradeTests {
    @Test("R7 할 일과 요일 습관은 언제나 해야 했던 일정이다")
    func todoAndWeekdayHabit() {
        let day = thisWeek[.monday]
        let schedule = Schedule(
            todos: [
                Todo(day: day, details: .sample, status: .completed),
                Todo(day: day, details: .sample),
                Todo(day: thisWeek[.tuesday], details: .sample)
            ],
            habits: [.ongoing(.weekdays([.monday]), completed: [.monday]), .ongoing(.weekdays([.tuesday]))]
        )
        #expect(schedule.progress(on: day) == DayProgress(completed: 2, required: 3))
    }

    @Test("R7 하지 않은 N회 습관은 안 하면 목표를 못 채우는 날에만 센다")
    func timesPerWeekCountsOnlyWhenNeeded() {
        let habits = [Habit.ongoing(.weekdays(everyDay), completed: everyDay), .ongoing(.timesPerWeek(3))]
        #expect(Schedule(habits: habits).percents() == [100, 100, 100, 100, 50, 50, 50])
    }

    @Test("R7 완료한 N회 습관은 목표를 넘겨도 센다")
    func completedTimesPerWeek() {
        let habit = Habit.ongoing(.timesPerWeek(1), completed: [.monday, .tuesday])
        #expect(Schedule(habits: [habit]).percents() == [100, 100, nil, nil, nil, nil, nil])
    }

    @Test("R8 수행률에 따라 엄마 표정이 달라진다")
    func momExpression() {
        #expect(MomExpression(DayProgress(completed: 3, required: 3)) == .smiling)
        #expect(MomExpression(DayProgress(completed: 199, required: 200)) == .neutral)
        #expect(MomExpression(DayProgress(completed: 1, required: 200)) == .neutral)
        #expect(MomExpression(DayProgress(completed: 0, required: 3)) == .angry)
        #expect(MomExpression(DayProgress(completed: 0, required: 0)) == .unknown)
    }

    @Test("R8 R10 설치하기 전 날짜는 일정이 있어도 물음표다")
    func expressionBeforeInstall() {
        let schedule = Schedule(habits: [.ongoing(.weekdays(everyDay), completed: [.monday, .tuesday])])
        let expressions = thisWeek.days.prefix(4).map {
            schedule.expression(on: $0, installedOn: thisWeek[.tuesday], today: thisWeek.sunday)
        }
        #expect(expressions == [.unknown, .smiling, .angry, .angry])
    }

    @Test("R8 끝나지 않은 오늘은 하나라도 해낼 때까지 물음표고, 하루가 지나면 화난 엄마다")
    func expressionOfToday() {
        let day = thisWeek[.tuesday]
        var schedule = Schedule(todos: [Todo(day: day, details: .sample), Todo(day: day, details: .sample)])
        func expression(today: CalendarDay) -> MomExpression {
            schedule.expression(on: day, installedOn: thisWeek.monday, today: today)
        }
        #expect(expression(today: day) == .undecided)
        #expect(expression(today: thisWeek[.wednesday]) == .angry)

        schedule.setCompleted(true, schedule.todos[0].id, on: day)
        #expect(expression(today: day) == .neutral)
        schedule.setCompleted(true, schedule.todos[1].id, on: day)
        #expect(expression(today: day) == .smiling)

        schedule = Schedule()
        #expect(expression(today: day) == .unknown)
    }

    @Test("R9 평균에 따라 등급이 정해진다", arguments: [
        (100.0, WeeklyGrade.su), (90, .su), (89.9, .woo), (70, .woo), (69.9, .mi),
        (50, .mi), (49.9, .yang), (30, .yang), (29.9, .ga), (0, .ga)
    ])
    func gradeFromAverage(average: Double, expected: WeeklyGrade) {
        #expect(WeeklyGrade(average: average) == expected)
    }

    @Test("R9 평균은 소수 둘째 자리에서 반올림한 뒤 비교한다")
    func roundsBeforeComparing() {
        // 89.95% → 90.0, 89.9% → 89.9
        #expect(WeeklyResult([DayProgress(completed: 1799, required: 2000)])?.grade == .su)
        #expect(WeeklyResult([DayProgress(completed: 1798, required: 2000)])?.grade == .woo)
    }

    struct Example: CustomTestStringConvertible {
        let testDescription: String
        let schedule: Schedule
        let percents: [Int?]
        let average: Double?
        let grade: WeeklyGrade?
    }

    static let examples: [Example] = [
        Example(
            testDescription: "매일 습관을 7일 완료하고, 주 3회 습관을 3번 완료",
            schedule: Schedule(habits: [
                .ongoing(.weekdays(everyDay), completed: everyDay),
                .ongoing(.timesPerWeek(3), completed: [.monday, .wednesday, .friday])
            ]),
            percents: [100, 100, 100, 100, 100, 100, 100], average: 100, grade: .su
        ),
        Example(
            testDescription: "주 3회 습관을 월 · 수 · 금에 완료",
            schedule: Schedule(habits: [
                .ongoing(.timesPerWeek(3), completed: [.monday, .wednesday, .friday])
            ]),
            percents: [100, nil, 100, nil, 100, nil, nil], average: 100, grade: .su
        ),
        Example(
            testDescription: "매일 습관을 6일 완료",
            schedule: Schedule(habits: [
                .ongoing(.weekdays(everyDay), completed: everyDay.subtracting([.sunday]))
            ]),
            percents: [100, 100, 100, 100, 100, 100, 0], average: 85.7, grade: .woo
        ),
        Example(
            testDescription: "월 · 수 · 금 습관을 2일 완료",
            schedule: Schedule(habits: [
                .ongoing(.weekdays([.monday, .wednesday, .friday]), completed: [.monday, .wednesday])
            ]),
            percents: [100, nil, 100, nil, 0, nil, nil], average: 66.7, grade: .mi
        ),
        Example(
            testDescription: "주 3회 습관을 월요일에 한 번만 완료",
            schedule: Schedule(habits: [.ongoing(.timesPerWeek(3), completed: [.monday])]),
            percents: [100, nil, nil, nil, nil, 0, 0], average: 33.3, grade: .yang
        ),
        Example(
            testDescription: "주 3회 습관을 한 번도 안 함",
            schedule: Schedule(habits: [.ongoing(.timesPerWeek(3))]),
            percents: [nil, nil, nil, nil, 0, 0, 0], average: 0, grade: .ga
        ),
        Example(
            testDescription: "주 6회 습관을 월요일에 완료하고 수요일을 미리 건너뛴 뒤, 화요일만 안 함",
            schedule: {
                var habit = Habit.ongoing(.timesPerWeek(6), completed: [.monday])
                habit.skip(on: thisWeek[.wednesday], today: thisWeek[.monday])
                for weekday in [Weekday.thursday, .friday, .saturday, .sunday] {
                    habit.setCompleted(true, on: thisWeek[weekday])
                }
                return Schedule(habits: [habit])
            }(),
            percents: [100, 0, nil, 100, 100, 100, 100], average: 83.3, grade: .woo
        ),
        Example(
            testDescription: "화요일 할 일을 미루고 수요일에 완료",
            schedule: {
                let todo = Todo(day: thisWeek[.tuesday], details: .sample)
                var schedule = Schedule(todos: [todo])
                if let next = schedule.postponeTodo(todo.id) {
                    schedule.setTodoCompleted(true, next)
                }
                return schedule
            }(),
            percents: [nil, nil, 100, nil, nil, nil, nil], average: 100, grade: .su
        ),
        Example(
            testDescription: "일정이 없음",
            schedule: Schedule(),
            percents: [nil, nil, nil, nil, nil, nil, nil], average: nil, grade: nil
        )
    ]

    @Test("R9 명세의 예시", arguments: examples)
    func specExample(example: Example) {
        let result = example.schedule.result(of: thisWeek)
        #expect(example.schedule.percents() == example.percents)
        #expect(result?.average == example.average)
        #expect(result?.grade == example.grade)
    }
}

/// 완료, 안 함, 건너뜀을 섞은 한 주의 모든 경우(3⁷가지)를 목표마다 확인한다.
@Suite("N회 습관의 모든 경우")
struct TimesPerWeekInvariantTests {
    enum Action: CaseIterable {
        case complete, nothing, skip
    }

    static let allWeeks: [[Action]] = (0..<7).reduce([[]]) { weeks, _ in
        weeks.flatMap { week in Action.allCases.map { week + [$0] } }
    }

    private func missedDays(_ habit: Habit) -> Int {
        thisWeek.days.count { habit.requirement(on: $0) == .missed }
    }

    private func completedDays(_ habit: Habit) -> Int {
        thisWeek.days.count { habit.status(on: $0) == .completed }
    }

    @Test("R7 날마다 그날 정하면 0%인 날의 수가 부족한 횟수와 같다", arguments: 1...6)
    func decidedDayByDay(goal: Int) {
        var failures = 0
        for week in Self.allWeeks {
            var habit = Habit.ongoing(.timesPerWeek(goal))
            for (day, action) in zip(thisWeek.days, week) {
                switch action {
                case .complete: habit.setCompleted(true, on: day)
                case .skip: habit.skip(on: day, today: day)
                case .nothing: break
                }
            }
            if missedDays(habit) != max(0, goal - completedDays(habit)) { failures += 1 }
        }
        #expect(failures == 0)
    }

    @Test("R5 R7 월요일에 한 주를 미리 건너뛰고 나중에 체크를 풀어도 같다", arguments: 1...6)
    func skippedInAdvanceThenUnchecked(goal: Int) {
        var failures = 0
        for week in Self.allWeeks {
            var habit = Habit.ongoing(.timesPerWeek(goal), completed: [.monday])
            for (day, action) in zip(thisWeek.days, week) where action == .skip {
                habit.skip(on: day, today: thisWeek[.monday])
            }
            for (day, action) in zip(thisWeek.days, week) where action != .skip {
                habit.setCompleted(action == .complete, on: day)
            }
            if missedDays(habit) != max(0, goal - completedDays(habit)) { failures += 1 }
        }
        #expect(failures == 0)
    }
}
