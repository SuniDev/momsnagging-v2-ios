import Foundation
import Testing
@testable import Domain

@Suite("알림 버튼으로 하는 동작")
struct ScheduleActionTests {
    private let monday = thisWeek[.monday]
    private let tuesday = thisWeek[.tuesday]
    private let details = ScheduleDetails(
        title: "장보기", timing: "퇴근할 때", reminder: TimeOfDay(hour: 19, minute: 30)
    )

    private func todo(_ status: Todo.Status = .pending, on day: CalendarDay = thisWeek[.monday]) -> Todo {
        Todo(day: day, details: details, status: status)
    }

    private func habit(_ recurrence: Recurrence, from day: CalendarDay = thisWeek[.monday]) -> Habit {
        Habit(startDay: day, details: details, recurrence: recurrence)
    }

    /// 예약한 알림마다 그 날짜와 버튼
    private func buttons(_ schedule: Schedule, today: CalendarDay = thisWeek[.monday]) -> [CalendarDay: [ScheduleAction]] {
        let naggings = schedule.naggings(
            NaggingSettings(), grades: GradeBook(), installedOn: monday, today: today,
            time: TimeOfDay(hour: 12, minute: 0)
        )
        return Dictionary(uniqueKeysWithValues: naggings.compactMap { nagging in
            guard case .item = nagging.reason, case .once(let day, _) = nagging.moment else { return nil }
            return (day, nagging.actions)
        })
    }

    // MARK: - 버튼

    @Test("R17 할 일은 완료와 미룸, 요일 습관은 완료를 할 수 있다")
    func todoAndWeekdays() {
        #expect(buttons(Schedule(todos: [todo()])) == [monday: [.complete, .postpone]])
        #expect(buttons(Schedule(habits: [habit(.weekdays(everyDay))]))[monday] == [.complete])
    }

    @Test("R17 N회 습관은 완료와 건너뜀을 할 수 있고, 울리는 날에 남은 건너뜀이 0이면 완료만 할 수 있다")
    func timesPerWeek() {
        var habit = habit(.timesPerWeek(3))
        var days = buttons(Schedule(habits: [habit]))
        // R5의 표처럼 하나도 하지 않은 금요일에는 더 건너뛸 수 없다.
        for day in thisWeek.days {
            #expect(days[day] == (day < thisWeek[.friday] ? [.complete, .skip] : [.complete]))
        }
        #expect(days[thisWeek.next.monday] == [.complete, .skip])

        habit.setCompleted(true, on: monday)
        days = buttons(Schedule(habits: [habit]))
        #expect(days[thisWeek[.friday]] == [.complete, .skip])
        #expect(days[thisWeek[.saturday]] == [.complete])
    }

    @Test("R17 주간 평가, 정기 잔소리, 사흘 연속 안 했을 때는 할 수 있는 동작이 없다")
    func otherNaggings() {
        let naggings = Schedule(habits: [habit(.weekdays(everyDay))]).naggings(
            NaggingSettings(), grades: GradeBook(), installedOn: monday, today: monday,
            time: TimeOfDay(hour: 12, minute: 0)
        )
        let others = naggings.filter { if case .item = $0.reason { false } else { true } }
        #expect(others.count == 11)
        #expect(others.flatMap(\.actions) == [])
    }

    // MARK: - 안 함일 때

    @Test("R17 할 일과 습관을 완료한다")
    func complete() throws {
        let schedule = Schedule(
            todos: [todo()], habits: [habit(.weekdays(everyDay)), habit(.timesPerWeek(3))]
        )
        for item in schedule.items(on: monday) {
            var changed = schedule
            #expect(try changed.perform(.complete, item.id, on: monday, today: monday))
            #expect(changed.items(on: monday).filter { $0.status == .completed }.map(\.id) == [item.id])
        }
    }

    @Test("R17 이번 주 목표를 채운 N회 습관도 더 완료할 수 있다")
    func completeOverGoal() throws {
        var habit = habit(.timesPerWeek(1))
        habit.setCompleted(true, on: monday)
        var schedule = Schedule(habits: [habit])
        #expect(try schedule.perform(.complete, habit.id, on: tuesday, today: tuesday))
        #expect(schedule.habits[0].status(on: tuesday) == .completed)
    }

    @Test("R4 R17 어제 온 알림에서 미루면, 어제 할 일이 미룸이 되고 오늘 할 일이 생긴다")
    func postponeYesterday() throws {
        let todo = todo()
        var schedule = Schedule(todos: [todo])
        #expect(try schedule.perform(.postpone, todo.id, on: monday, today: tuesday))
        #expect(schedule.items(on: monday).map(\.status) == [.postponed])
        #expect(schedule.items(on: tuesday).map(\.status) == [.pending])
        #expect(schedule.items(on: tuesday).map(\.details) == [details])
    }

    @Test("R5 R17 어제 온 알림에서 건너뛰면 어제를 건너뛴다")
    func skipYesterday() throws {
        let habit = habit(.timesPerWeek(6))
        var schedule = Schedule(habits: [habit])
        #expect(try schedule.perform(.skip, habit.id, on: monday, today: tuesday))
        #expect(schedule.habits[0].status(on: monday) == .skipped)
        #expect(schedule.habits[0].status(on: tuesday) == .pending)
    }

    // MARK: - 알림이 온 뒤에 바뀌었을 때

    /// 바꾸지 않은 까닭. 이미 누른 대로 되어 있으면 `nil`이다.
    private func refusal(
        _ action: ScheduleAction, _ id: ScheduleItem.ID, in schedule: Schedule, today: CalendarDay = thisWeek[.monday]
    ) -> ScheduleActionRefusal? {
        var changed = schedule
        defer { #expect(changed == schedule) }
        do {
            #expect(try changed.perform(action, id, on: monday, today: today) == false)
            return nil
        } catch {
            return error
        }
    }

    @Test("R17 이미 누른 대로 되어 있으면 그대로 둔다")
    func alreadyDone() {
        let completed = todo(.completed)
        #expect(refusal(.complete, completed.id, in: Schedule(todos: [completed])) == nil)

        let postponed = todo(.postponed(next: UUID()))
        #expect(refusal(.postpone, postponed.id, in: Schedule(todos: [postponed])) == nil)

        var skipped = habit(.timesPerWeek(3))
        skipped.skip(on: monday, today: monday)
        #expect(refusal(.skip, skipped.id, in: Schedule(habits: [skipped])) == nil)
    }

    @Test("R3 R17 이미 완료했거나 미뤘거나 건너뛴 일정은 다른 상태로 바꾸지 않는다")
    func alreadyDecided() {
        let completed = todo(.completed)
        #expect(refusal(.postpone, completed.id, in: Schedule(todos: [completed])) == .alreadyCompleted)

        let postponed = todo(.postponed(next: UUID()))
        #expect(refusal(.complete, postponed.id, in: Schedule(todos: [postponed])) == .alreadyPostponed)

        var habit = habit(.timesPerWeek(3))
        habit.skip(on: monday, today: monday)
        #expect(refusal(.complete, habit.id, in: Schedule(habits: [habit])) == .alreadySkipped)
        habit.cancelSkip(on: monday)
        habit.setCompleted(true, on: monday)
        #expect(refusal(.skip, habit.id, in: Schedule(habits: [habit])) == .alreadyCompleted)
    }

    @Test("R5 R17 남은 건너뜀이 0이면 건너뛰지 않는다")
    func noSkipsLeft() {
        var habit = habit(.timesPerWeek(6))
        habit.skip(on: thisWeek[.wednesday], today: monday)
        #expect(refusal(.skip, habit.id, in: Schedule(habits: [habit])) == .noSkipsLeft)

        // 알림이 온 뒤에 요일 습관으로 바꿨을 때
        let weekdays = self.habit(.weekdays(everyDay))
        #expect(refusal(.skip, weekdays.id, in: Schedule(habits: [weekdays])) == .noSkipsLeft)
    }

    @Test("R17 지웠거나 날짜를 바꿔 그날에 없는 일정은 바꾸지 않는다", arguments: ScheduleAction.allCases)
    func notFound(action: ScheduleAction) {
        #expect(refusal(action, UUID(), in: Schedule(todos: [todo()])) == .notFound)

        let moved = todo(on: tuesday)
        #expect(refusal(action, moved.id, in: Schedule(todos: [moved])) == .notFound)

        let notToday = habit(.weekdays([.tuesday]))
        #expect(refusal(action, notToday.id, in: Schedule(habits: [notToday])) == .notFound)
    }
}
