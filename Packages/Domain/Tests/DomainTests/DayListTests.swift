import Foundation
import Testing
@testable import Domain

@Suite("하루 목록과 순서")
struct DayListTests {
    private let tuesday = thisWeek[.tuesday]

    private func todo(_ title: String, on day: CalendarDay) -> Todo {
        Todo(day: day, details: ScheduleDetails(title: title, timing: "아무때나", reminder: nil))
    }

    private func habit(_ title: String, _ recurrence: Recurrence) -> Habit {
        Habit(
            startDay: thisWeek.monday,
            details: ScheduleDetails(title: title, timing: "아무때나", reminder: nil),
            recurrence: recurrence
        )
    }

    private func titles(_ schedule: Schedule, on day: CalendarDay) -> [String] {
        schedule.items(on: day).map(\.details.title)
    }

    /// 화요일: 물, 장보기, 스트레칭, 독서 / 수요일: 물, 청소, 스트레칭
    private func sampleSchedule() -> Schedule {
        var schedule = Schedule()
        schedule.add(habit("물", .weekdays(everyDay)))
        schedule.add(todo("장보기", on: thisWeek[.tuesday]))
        schedule.add(todo("청소", on: thisWeek[.wednesday]))
        schedule.add(habit("스트레칭", .timesPerWeek(3)))
        schedule.add(habit("독서", .weekdays([.tuesday, .thursday])))
        return schedule
    }

    private func reorder(_ schedule: inout Schedule, on day: CalendarDay, _ titles: [String]) {
        let items = schedule.items(on: day)
        schedule.reorder(titles.compactMap { title in items.first { $0.details.title == title }?.id })
    }

    // MARK: 목록

    @Test("R2 할 일과 습관을 한 목록에 추가한 순서대로 보여준다")
    func mixedList() {
        let schedule = sampleSchedule()
        #expect(titles(schedule, on: thisWeek.monday) == ["물", "스트레칭"])
        #expect(titles(schedule, on: thisWeek[.tuesday]) == ["물", "장보기", "스트레칭", "독서"])
        #expect(titles(schedule, on: thisWeek[.wednesday]) == ["물", "청소", "스트레칭"])
        #expect(titles(schedule, on: thisWeek.previous.sunday) == [])
    }

    @Test("R2 종류와 상태를 함께 알려준다")
    func kindAndStatus() throws {
        var schedule = sampleSchedule()
        let items = schedule.items(on: tuesday)
        #expect(items.map(\.kind) == [
            .habit(.weekdays(everyDay)), .todo, .habit(.timesPerWeek(3)), .habit(.weekdays([.tuesday, .thursday]))
        ])
        #expect(items.allSatisfy { $0.status == .pending })

        schedule.setCompleted(true, items[0].id, on: tuesday)
        _ = try schedule.requirePostpone(items[1].id)
        schedule.updateHabit(items[2].id) { $0.skip(on: tuesday, today: tuesday) }
        #expect(schedule.items(on: tuesday).map(\.status) == [.completed, .postponed, .skipped, .pending])
        #expect(schedule.items(on: thisWeek[.wednesday]).allSatisfy { $0.status == .pending })
    }

    // MARK: 완료와 삭제

    @Test("R3 완료는 그 날짜에만 적용되고 다시 풀 수 있다")
    func completeAndUndo() {
        var schedule = sampleSchedule()
        let before = schedule
        for item in schedule.items(on: tuesday) {
            #expect(schedule.setCompleted(true, item.id, on: tuesday) == true)
        }
        #expect(schedule.items(on: tuesday).allSatisfy { $0.status == .completed })
        #expect(schedule.items(on: thisWeek.monday).allSatisfy { $0.status == .pending })

        for item in schedule.items(on: tuesday) {
            #expect(schedule.setCompleted(false, item.id, on: tuesday) == true)
        }
        #expect(schedule == before)
    }

    @Test("R3 없는 일정이나 그날 보이지 않는 습관은 체크할 수 없다")
    func cannotCompleteHiddenItem() throws {
        var schedule = sampleSchedule()
        let reading = try #require(schedule.items(on: tuesday).last)
        #expect(schedule.setCompleted(true, reading.id, on: thisWeek[.wednesday]) == false)
        #expect(schedule.setCompleted(true, UUID(), on: tuesday) == false)
        #expect(schedule.setCompleted(true, reading.id, on: tuesday) == true)
    }

    @Test("R6 습관은 보고 있던 날짜부터, 할 일은 그 할 일만 지운다")
    func delete() {
        var schedule = sampleSchedule()
        let items = schedule.items(on: tuesday)
        schedule.delete(items[0].id, from: tuesday)
        schedule.delete(items[1].id, from: tuesday)

        #expect(titles(schedule, on: thisWeek.monday) == ["물", "스트레칭"])
        #expect(titles(schedule, on: tuesday) == ["스트레칭", "독서"])
        #expect(titles(schedule, on: thisWeek[.wednesday]) == ["청소", "스트레칭"])
        #expect(schedule.habits.count == 3)
        #expect(schedule.todos.count == 1)
    }

    @Test("R6 시작한 날부터 지운 습관은 남길 기록이 없어 통째로 지운다")
    func deleteFromStartDay() {
        var schedule = sampleSchedule()
        let water = schedule.items(on: thisWeek.monday)[0]
        schedule.delete(water.id, from: thisWeek.monday)
        #expect(schedule.habit(water.id) == nil)
        #expect(titles(schedule, on: tuesday) == ["장보기", "스트레칭", "독서"])
    }

    // MARK: 순서

    @Test("R6 순서를 바꾸면 모든 날짜에 적용된다")
    func reorderAppliesToEveryDay() {
        var schedule = sampleSchedule()
        reorder(&schedule, on: tuesday, ["스트레칭", "독서", "물", "장보기"])
        #expect(titles(schedule, on: tuesday) == ["스트레칭", "독서", "물", "장보기"])
        #expect(titles(schedule, on: thisWeek[.wednesday]) == ["스트레칭", "청소", "물"])
        #expect(titles(schedule, on: thisWeek[.thursday]) == ["스트레칭", "독서", "물"])
    }

    @Test("R6 그날 보이지 않는 일정의 자리는 그대로다")
    func hiddenItemsKeepTheirPlace() throws {
        var schedule = sampleSchedule()
        let before = try #require(schedule.todos.first { $0.details.title == "청소" }).position
        reorder(&schedule, on: tuesday, ["독서", "스트레칭", "장보기", "물"])
        #expect(schedule.todos.first { $0.details.title == "청소" }?.position == before)
    }

    @Test("R6 새 일정은 맨 아래에 붙는다. 미뤄서 생긴 할 일도 같다")
    func newItemsGoLast() throws {
        var schedule = sampleSchedule()
        reorder(&schedule, on: tuesday, ["장보기", "독서", "스트레칭", "물"])
        schedule.add(todo("분리수거", on: tuesday))
        #expect(titles(schedule, on: tuesday) == ["장보기", "독서", "스트레칭", "물", "분리수거"])

        let shopping = schedule.items(on: tuesday)[0]
        _ = try schedule.requirePostpone(shopping.id)
        #expect(titles(schedule, on: thisWeek[.wednesday]) == ["청소", "스트레칭", "물", "장보기"])
    }

    @Test("R6 지운 일정이 있어도 순서가 어긋나지 않는다")
    func reorderAfterDelete() {
        var schedule = sampleSchedule()
        let shopping = schedule.items(on: tuesday)[1]
        schedule.delete(shopping.id, from: tuesday)
        reorder(&schedule, on: tuesday, ["독서", "물", "스트레칭"])
        #expect(titles(schedule, on: tuesday) == ["독서", "물", "스트레칭"])
        schedule.add(todo("분리수거", on: tuesday))
        #expect(titles(schedule, on: tuesday).last == "분리수거")
    }

    @Test("R6 자리 번호가 겹쳐도 바꾼 순서대로 나온다")
    func reorderWithSamePositions() {
        var schedule = Schedule(
            todos: ["가", "나", "다"].map { todo($0, on: tuesday) }, habits: [habit("라", .timesPerWeek(1))]
        )
        #expect(titles(schedule, on: tuesday) == ["가", "나", "다", "라"])
        reorder(&schedule, on: tuesday, ["라", "다", "나", "가"])
        #expect(titles(schedule, on: tuesday) == ["라", "다", "나", "가"])
    }

    @Test("R6 순서를 바꿔도 자리가 달라진 일정만 바뀐다")
    func reorderChangesOnlyMovedItems() {
        var schedule = sampleSchedule()
        let before = schedule
        reorder(&schedule, on: tuesday, ["물", "장보기", "독서", "스트레칭"])
        #expect(schedule.todos == before.todos)
        #expect(zip(schedule.habits, before.habits).count { $0 != $1 } == 2)
    }

    @Test("R6 없는 일정이나 겹친 일정이 섞이면 순서를 바꾸지 않는다")
    func rejectsWrongOrder() {
        var schedule = sampleSchedule()
        let before = schedule
        let ids = schedule.items(on: tuesday).map(\.id)
        #expect(schedule.reorder(ids + [UUID()]) == false)
        #expect(schedule.reorder([ids[0], ids[0]]) == false)
        #expect(schedule == before)
        #expect(schedule.reorder(ids.reversed()) == true)
    }
}
