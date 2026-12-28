import Domain
import Foundation
import Testing
@testable import MomsNagging

/// 2026년 12월 28일 월요일
private let monday = CalendarDay(year: 2026, month: 12, day: 28)!

@Suite("주간 평가와 상장")
struct GradeStoreTests {
    private final class FakeRepository: GradeRepository {
        struct SaveError: Error {}
        var stored = GradeBook()
        var saveCount = 0
        var failsToSave = false

        func load() -> GradeBook { stored }

        func save(_ book: GradeBook, replacing old: GradeBook) throws {
            if failsToSave { throw SaveError() }
            #expect(old == stored)
            stored = book
            saveCount += 1
        }
    }

    /// 오늘까지 매일 해낸 습관
    private func perfectSchedule(weeks: Int) -> Schedule {
        let start = monday.adding(days: -7 * weeks)
        var habit = Habit(
            startDay: start, details: ScheduleDetails(title: "물 마시기", timing: "아무때나", reminder: nil),
            recurrence: .weekdays(Set(Weekday.allCases))
        )
        (0..<7 * weeks).forEach { habit.setCompleted(true, on: start.adding(days: $0)) }
        return Schedule(habits: [habit])
    }

    private func profile(installedWeeksAgo weeks: Int) -> UserProfile {
        UserProfile(installedDay: monday.adding(days: -7 * weeks), nickname: .son)
    }

    @Test("R10 R11 주간 평가를 먼저, 새 상장을 다음에 하나씩 보여준다")
    func news() throws {
        let repository = FakeRepository()
        let store = try GradeStore(repository: repository)
        store.settle(perfectSchedule(weeks: 5), for: profile(installedWeeksAgo: 5), today: monday)
        #expect(store.news == [.lastWeek(.su), .award(.neighborhood)])
        #expect(repository.stored == store.book)
        #expect(store.book.grades.count == 5)

        store.dismissNews()
        #expect(store.news == [.award(.neighborhood)])
        store.dismissNews()
        #expect(store.news.isEmpty)
        store.dismissNews()
        #expect(store.news.isEmpty)
    }

    @Test("R10 앱을 다시 열어도 닫은 주간 평가를 또 보여주지 않는다")
    func onlyOnce() throws {
        let repository = FakeRepository()
        let schedule = perfectSchedule(weeks: 1)
        let store = try GradeStore(repository: repository)
        store.settle(schedule, for: profile(installedWeeksAgo: 1), today: monday)
        store.dismissNews()
        store.settle(schedule, for: profile(installedWeeksAgo: 1), today: monday)
        #expect(store.news.isEmpty)

        let reopened = try GradeStore(repository: repository)
        reopened.settle(schedule, for: profile(installedWeeksAgo: 1), today: monday.adding(days: 3))
        #expect(reopened.news.isEmpty)
        #expect(repository.saveCount == 2)
    }

    @Test("R10 R11 다 보기 전에 앱이 꺼지면 다시 켰을 때 보여준다")
    func showsAgainUntilSeen() throws {
        let repository = FakeRepository()
        let schedule = perfectSchedule(weeks: 5)
        let store = try GradeStore(repository: repository)
        store.settle(schedule, for: profile(installedWeeksAgo: 5), today: monday)
        store.dismissNews()
        // 상장을 보는 중에 앱을 나갔다 와도 주간 평가로 돌아가지 않는다.
        store.settle(schedule, for: profile(installedWeeksAgo: 5), today: monday)
        #expect(store.news == [.award(.neighborhood)])

        let reopened = try GradeStore(repository: repository)
        reopened.settle(schedule, for: profile(installedWeeksAgo: 5), today: monday.adding(days: 1))
        #expect(reopened.news == [.lastWeek(.su), .award(.neighborhood)])
    }

    @Test("R10 일정이 없던 지난주는 앱을 다시 열고 지난 날짜로 습관을 만들어도 성적이 나오지 않는다")
    func pastHabitAfterSettling() throws {
        let repository = FakeRepository()
        let profile = profile(installedWeeksAgo: 1)
        try GradeStore(repository: repository).settle(Schedule(), for: profile, today: monday)

        let reopened = try GradeStore(repository: repository)
        reopened.settle(perfectSchedule(weeks: 1), for: profile, today: monday)
        #expect(reopened.news.isEmpty)
        #expect(reopened.book.grades.isEmpty)
    }

    @Test("저장에 실패하면 보여주지 않고, 다음에 다시 정한다")
    func saveFailure() throws {
        let repository = FakeRepository()
        repository.failsToSave = true
        let store = try GradeStore(repository: repository)
        store.settle(perfectSchedule(weeks: 1), for: profile(installedWeeksAgo: 1), today: monday)
        #expect(store.news.isEmpty)
        #expect(store.book == GradeBook())
        #expect(store.isSaveErrorPresented)

        repository.failsToSave = false
        store.settle(perfectSchedule(weeks: 1), for: profile(installedWeeksAgo: 1), today: monday)
        #expect(store.news == [.lastWeek(.su)])
    }

    @Test("R11 호칭을 딸로 고른 사람에게만 엄친딸로 보여준다")
    func awardNames() {
        for award in Award.allCases {
            #expect(String(localized: award.name(for: .daughter)).hasSuffix("엄친딸"))
            #expect(String(localized: award.name(for: .son)).hasSuffix("엄친아"))
            #expect(String(localized: award.name(for: Nickname(custom: "우리 딸")!)).hasSuffix("엄친아"))
        }
    }

    @Test("R10 성격마다 등급을 보고 하는 말이 다르다")
    func comments() {
        let comments = MomPersonality.allCases.flatMap { personality in
            [WeeklyGrade.su, .woo, .mi, .yang].map { String(localized: personality.comment(on: $0, for: "아들")) }
        }
        #expect(Set(comments).count == 12)
    }
}

@Suite("일기 저장하기")
struct DiaryStoreTests {
    private final class FakeRepository: DiaryRepository {
        struct SaveError: Error {}
        var failsToSave = false

        func load() -> [Diary] { [Diary(day: monday, title: "월요일", content: "처음 쓴 일기")] }
        func save(_ diary: Diary) throws { if failsToSave { throw SaveError() } }
        func delete(on day: CalendarDay) throws { if failsToSave { throw SaveError() } }
    }

    private let changed = Diary(day: monday, title: "월요일", content: "바꾼 일기")

    @Test("하루에 일기는 하나다")
    func onePerDay() throws {
        let store = try DiaryStore(repository: FakeRepository())
        #expect(store.save(changed))
        #expect(store.diaries == [monday: changed])
        store.delete(on: monday)
        #expect(store.diaries.isEmpty)
    }

    @Test("저장에 실패하면 화면의 값도 바꾸지 않고 알려준다")
    func saveFailure() throws {
        let repository = FakeRepository()
        repository.failsToSave = true
        let store = try DiaryStore(repository: repository)
        #expect(!store.save(changed))
        store.delete(on: monday)
        #expect(store.diaries[monday]?.content == "처음 쓴 일기")
        #expect(store.isSaveErrorPresented)
    }
}
