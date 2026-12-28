import Foundation
import Testing
@testable import Domain

@Suite("할 일 미룸")
struct PostponeTests {
    private let details = ScheduleDetails(
        title: "장보기", timing: "퇴근할 때", reminder: TimeOfDay(hour: 19, minute: 30)
    )

    private func scheduleWithTodo(on day: CalendarDay = thisWeek[.tuesday]) -> (Schedule, Todo.ID) {
        let todo = Todo(day: day, details: details)
        return (Schedule(todos: [todo]), todo.id)
    }

    @Test("R4 미루면 다음 날에 이름, 수행 시간, 알림 시각이 같은 할 일이 생긴다")
    func postpone() throws {
        var (schedule, id) = scheduleWithTodo()
        let nextID = try schedule.requirePostpone(id)
        let next = try #require(schedule.todo(nextID))

        #expect(schedule.todo(id)?.status == .postponed(next: nextID))
        #expect(next.day == thisWeek[.wednesday])
        #expect(next.details == details)
        #expect(next.status == .pending)
    }

    @Test("R4 오늘이 며칠이든 그 할 일 날짜의 다음 날로 미룬다")
    func postponeAcrossYear() throws {
        let newYearsEve = try #require(CalendarDay(year: 2026, month: 12, day: 31))
        var (schedule, id) = scheduleWithTodo(on: newYearsEve)
        let nextID = try schedule.requirePostpone(id)
        #expect(schedule.todo(nextID)?.day == CalendarDay(year: 2027, month: 1, day: 1))
    }

    @Test("R4 취소하면 안 함으로 돌아가고 다음 날 할 일은 지워진다")
    func cancel() throws {
        var (schedule, id) = scheduleWithTodo()
        let nextID = try schedule.requirePostpone(id)

        #expect(schedule.cancelPostponement(of: id) == true)
        #expect(schedule.todo(id)?.status == .pending)
        #expect(schedule.todo(nextID) == nil)
        #expect(schedule.todos.count == 1)
    }

    @Test("R4 다음 날 할 일을 완료했으면 취소할 수 없다")
    func cannotCancelAfterCompletion() throws {
        var (schedule, id) = scheduleWithTodo()
        let nextID = try schedule.requirePostpone(id)
        schedule.setTodoCompleted(true, nextID)

        #expect(schedule.cancelPostponement(of: id) == false)
        #expect(schedule.todo(nextID)?.status == .completed)

        schedule.setTodoCompleted(false, nextID)
        #expect(schedule.cancelPostponement(of: id) == true)
    }

    @Test("R4 다음 날 할 일을 다시 미뤘으면 취소할 수 없다")
    func cannotCancelAfterSecondPostponement() throws {
        var (schedule, id) = scheduleWithTodo()
        let secondID = try schedule.requirePostpone(id)
        let thirdID = try schedule.requirePostpone(secondID)
        #expect(schedule.cancelPostponement(of: id) == false)

        // 뒤에서부터 차례로 취소하면 된다.
        #expect(schedule.cancelPostponement(of: secondID) == true)
        #expect(schedule.cancelPostponement(of: id) == true)
        #expect(schedule.todo(thirdID) == nil)
        #expect(schedule.todos.map(\.id) == [id])
    }

    @Test("R4 미뤄서 생긴 할 일을 고쳤으면, 취소할 때 함께 지워질 그 할 일을 알려준다")
    func editedTodoRemovedByCancelling() throws {
        let (original, id) = scheduleWithTodo()
        var schedule = original
        let nextID = try schedule.requirePostpone(id)
        #expect(schedule.editedTodoRemoved(byCancelling: id) == nil)
        #expect(schedule.editedTodoRemoved(byCancelling: nextID) == nil)

        let wednesday = thisWeek[.wednesday]
        var renamed = details
        renamed.title = "장보기, 우유 꼭 사기"
        var retimed = details
        retimed.timing = "자기 전"
        var silent = details
        silent.reminder = nil
        for (day, details) in [
            (wednesday, renamed), (wednesday, retimed), (wednesday, silent), (thisWeek[.friday], details)
        ] {
            var edited = schedule
            edited.editTodo(nextID, day: day, details: details)
            #expect(edited.editedTodoRemoved(byCancelling: id)?.id == nextID)

            // 고쳤다가 되돌려 놓았으면 묻지 않아도 된다.
            edited.editTodo(nextID, day: wednesday, details: self.details)
            #expect(edited.editedTodoRemoved(byCancelling: id) == nil)
        }
    }

    @Test("R4 취소할 수 없거나 이미 지운 할 일이면 함께 지워질 것이 없다")
    func nothingRemovedByCancelling() throws {
        var (schedule, id) = scheduleWithTodo()
        #expect(schedule.editedTodoRemoved(byCancelling: id) == nil)
        let nextID = try schedule.requirePostpone(id)
        schedule.editTodo(nextID, day: thisWeek[.friday], details: .sample)
        schedule.setTodoCompleted(true, nextID)
        #expect(schedule.editedTodoRemoved(byCancelling: id) == nil)
        schedule.deleteTodo(nextID)
        #expect(schedule.editedTodoRemoved(byCancelling: id) == nil)
    }

    @Test("R4 다음 날 할 일을 이미 지웠어도 취소할 수 있다")
    func cancelAfterNextWasDeleted() throws {
        var (schedule, id) = scheduleWithTodo()
        let nextID = try schedule.requirePostpone(id)
        schedule.deleteTodo(nextID)
        #expect(schedule.cancelPostponement(of: id) == true)
        #expect(schedule.todo(id)?.status == .pending)
    }

    @Test("R4 두 번 미룬 할 일의 가운데 것을 지워도, 처음 것을 취소하면 하나만 남는다")
    func deleteMiddleOfChain() throws {
        var (schedule, id) = scheduleWithTodo()
        let secondID = try schedule.requirePostpone(id)
        let thirdID = try schedule.requirePostpone(secondID)
        schedule.delete(secondID, from: thisWeek[.wednesday])
        #expect(schedule.todo(id)?.status == .postponed(next: thirdID))
        // 함께 지워질 할 일이 다음 날 것이 아니므로 먼저 묻는다.
        #expect(schedule.editedTodoRemoved(byCancelling: id)?.id == thirdID)

        // 마지막 것을 완료했으면 처음 것을 되돌리지 않는다.
        var completed = schedule
        completed.setTodoCompleted(true, thirdID)
        #expect(completed.cancelPostponement(of: id) == false)

        #expect(schedule.cancelPostponement(of: id) == true)
        #expect(schedule.todos.map(\.id) == [id])
    }

    @Test("R3 완료했거나 이미 미룬 할 일은 미룰 수 없고, 미룬 할 일은 체크할 수 없다")
    func onlyPendingCanBePostponed() throws {
        var (schedule, id) = scheduleWithTodo()
        schedule.setTodoCompleted(true, id)
        #expect(schedule.postponeTodo(id) == nil)
        #expect(schedule.cancelPostponement(of: id) == false)

        schedule.setTodoCompleted(false, id)
        _ = try schedule.requirePostpone(id)
        #expect(schedule.postponeTodo(id) == nil)
        #expect(schedule.setTodoCompleted(true, id) == false)
        #expect(schedule.todos.count == 2)
    }

    @Test("R6 할 일의 날짜는 언제든 바꿀 수 있다")
    func editTodo() {
        var (schedule, id) = scheduleWithTodo()
        schedule.setTodoCompleted(true, id)
        #expect(schedule.editTodo(id, day: thisWeek[.friday], details: .sample) == true)
        #expect(schedule.todo(id)?.day == thisWeek[.friday])
        #expect(schedule.todo(id)?.details == .sample)
        #expect(schedule.todo(id)?.status == .completed)
    }
}
