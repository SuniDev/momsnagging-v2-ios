import Domain
import Testing
@testable import MomsNagging

private let christmas = CalendarDay(year: 2026, month: 12, day: 25)!

@Suite("일정 바꾸기")
struct ScheduleStoreTests {
    private final class FakeRepository: ScheduleRepository {
        struct SaveError: Error {}
        var stored = Schedule()
        var saveCount = 0
        var failsToSave = false

        func load() -> Schedule { stored }

        func save(_ schedule: Schedule, replacing old: Schedule) throws {
            if failsToSave { throw SaveError() }
            #expect(old == stored)
            stored = schedule
            saveCount += 1
        }
    }

    private let todo = Todo(day: christmas, details: ScheduleDetails(title: "장보기", timing: "아무때나", reminder: nil))

    @Test("바꾸면 바로 저장된다")
    func update() throws {
        let repository = FakeRepository()
        let store = try ScheduleStore(repository: repository)
        #expect(store.update { $0.add(todo); return true })
        #expect(store.update { $0.setCompleted(true, todo.id, on: christmas) })
        #expect(store.schedule.items(on: christmas).map(\.status) == [.completed])
        #expect(repository.stored == store.schedule)
        #expect(repository.saveCount == 2)
    }

    @Test("바꿀 것이 없으면 저장하지 않는다")
    func noChange() throws {
        let repository = FakeRepository()
        let store = try ScheduleStore(repository: repository)
        #expect(store.update { $0.setCompleted(true, todo.id, on: christmas) } == false)
        #expect(repository.saveCount == 0)
        #expect(!store.isSaveErrorPresented)
    }

    @Test("저장에 실패하면 화면의 값도 바꾸지 않고 알려준다")
    func saveFailure() throws {
        let repository = FakeRepository()
        repository.stored = Schedule(todos: [todo])
        repository.failsToSave = true
        let store = try ScheduleStore(repository: repository)
        #expect(store.update { $0.setCompleted(true, todo.id, on: christmas) } == false)
        #expect(store.schedule.items(on: christmas).map(\.status) == [.pending])
        #expect(store.isSaveErrorPresented)
    }
}

@Suite("날짜")
struct DateTests {
    @Test("R1 앱을 켜 둔 채 자정이 지나면 오늘이 바뀐다")
    func midnight() {
        var now = christmas
        let clock = TodayClock { now }
        #expect(clock.today == christmas)

        now = christmas.adding(days: 1)
        #expect(clock.today == christmas)
        clock.refresh()
        #expect(clock.today == christmas.adding(days: 1))
    }

    @Test("날짜를 짧게 쓰고, 읽을 때는 요일까지 읽는다")
    func text() throws {
        let newYear = try #require(CalendarDay(year: 2027, month: 1, day: 3))
        #expect(newYear.shortText == "27.01.03")
        #expect(newYear.fullText == "2027.01.03 (일)")
        #expect(newYear.spokenText == "1월 3일 일요일")
        #expect(christmas.monthAndDay == "12월 25일")
    }
}
