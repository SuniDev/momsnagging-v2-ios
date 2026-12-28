import Domain
import Foundation
import SwiftData
import Testing
import UserNotifications
@testable import MomsNagging

private let christmas = CalendarDay(year: 2026, month: 12, day: 25)!
private let evening = TimeOfDay(hour: 19, minute: 30)

@Suite("잔소리 문구")
struct NaggingTextTests {
    private func text(
        _ reason: Nagging.Reason, on day: CalendarDay = christmas, _ personality: MomPersonality = .warm,
        nickname: Nickname = .son
    ) -> NaggingText {
        NaggingText(
            Nagging(reason: reason, moment: .once(day, evening)),
            for: UserProfile(installedDay: christmas, nickname: nickname, personality: personality)
        )
    }

    @Test("R14 제목은 일정 이름이고, 본문은 호칭과 잔소리 문구다")
    func format() {
        let text = text(.item(UUID(), title: "세탁소 들르기"), .cool, nickname: Nickname(custom: "우리 강아지")!)
        #expect(text.title == "세탁소 들르기")
        #expect(text.body.hasPrefix("우리 강아지, "))
        let phrases = MomPersonality.cool.itemNaggings.map { String(localized: $0) }
        #expect(phrases.contains(String(text.body.dropFirst("우리 강아지, ".count))))
    }

    @Test("R14 추천 습관은 그 습관의 문구를 쓰고, 이름을 바꾸면 기본 문구를 쓴다")
    func recommendedHabit() {
        #expect(text(.item(UUID(), title: "아침 5시에 일어나기")).body == "아들, 어제 깨워 달라던 5시야~ 오늘도 파이팅!")
        let phrases = MomPersonality.warm.itemNaggings.map { "아들, \(String(localized: $0))" }
        #expect(phrases.contains(text(.item(UUID(), title: "아침 4시에 일어나기")).body))
    }

    @Test("R14 추천 습관 60개는 성격마다 다른 문구를 쓰고, 서로 겹치지 않는다")
    func recommendedPhrases() {
        let phrases = HabitCategory.allCases.flatMap(\.habits).flatMap { habit in
            MomPersonality.allCases.map { String(localized: habit.nagging($0)) }
        }
        #expect(phrases.count == 180)
        #expect(Set(phrases).count == 180)
        #expect(phrases.allSatisfy { !$0.isEmpty && $0.count <= 40 })
    }

    @Test("직접 만든 일정에는 날마다 다른 말을 하고, 다시 예약해도 그 날짜의 말은 같다", arguments: MomPersonality.allCases)
    func changesDaily(personality: MomPersonality) {
        let week = (0..<5).map { text(.item(UUID(), title: "세탁소 들르기"), on: christmas.adding(days: $0), personality).body }
        #expect(Set(week).count == 5)
        #expect(week[0] == text(.item(UUID(), title: "세탁소 들르기"), personality).body)
    }

    @Test("R13 정기 잔소리, 주간 평가, 사흘 연속 안 했을 때도 성격마다 다르게 말한다")
    func otherPhrases() {
        let reasons = RegularNagging.allCases.map(Nagging.Reason.regular) + [.weeklyReport, .absence]
        let bodies = reasons.flatMap { reason in MomPersonality.allCases.map { text(reason, $0).body } }
        #expect(Set(bodies).count == 33)
    }
}

/// 예약을 받아 두기만 하는 가짜
private final class FakeQueue: NaggingQueue {
    private(set) var requests: [String: UNNotificationRequest] = [:]
    var isAllowed = true

    func pendingIDs() async -> Set<String> {
        await Task.yield()
        return Set(requests.keys)
    }

    func remove(_ ids: Set<String>) {
        ids.forEach { requests[$0] = nil }
    }

    func add(_ request: UNNotificationRequest) async throws {
        await Task.yield()
        guard isAllowed else { throw UNError(.notificationsNotAllowed) }
        requests[request.identifier] = request
    }

    func components(_ id: String) -> DateComponents? {
        (requests[id]?.trigger as? UNCalendarNotificationTrigger)?.dateComponents
    }

    var itemRequests: [UNNotificationRequest] {
        requests.values.filter { $0.identifier.hasPrefix("item-") }
    }
}

@Suite("알림 예약")
struct NaggingKeeperTests {
    private let queue = FakeQueue()
    private let profile: ProfileStore
    private let schedule: ScheduleStore
    private let keeper: NaggingKeeper

    init() throws {
        let container = try ModelContainer(
            for: Schema(versionedSchema: StorageSchemaV1.self),
            configurations: ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        )
        profile = try ProfileStore(repository: SwiftDataProfileRepository(container: container))
        schedule = try ScheduleStore(repository: SwiftDataScheduleRepository(container: container))
        // 기기의 시간대로 2026년 12월 25일 정오
        let noon = Calendar(identifier: .gregorian)
            .date(from: DateComponents(year: 2026, month: 12, day: 25, hour: 12))!
        let grades = try GradeStore(repository: SwiftDataGradeRepository(container: container))
        keeper = NaggingKeeper(profile: profile, schedule: schedule, grades: grades, queue: queue) { noon }
    }

    private func addTodo(_ title: String = "세탁소 들르기", on day: CalendarDay = christmas) -> Todo {
        let todo = Todo(day: day, details: ScheduleDetails(title: title, timing: "아무 때나", reminder: evening))
        schedule.update {
            $0.add(todo)
            return true
        }
        return todo
    }

    @Test("R13 기기 달력이 그레고리력이 아니어도 같은 순간으로 예약한다", arguments: [
        Calendar.Identifier.gregorian, .buddhist, .japanese, .republicOfChina
    ])
    func deviceCalendar(identifier: Calendar.Identifier) throws {
        let calendar = Calendar(identifier: identifier)
        let nagging = Nagging(reason: .absence, moment: .once(christmas, evening))
        let user = UserProfile(installedDay: christmas, nickname: .son)
        let request = UNNotificationRequest(nagging, for: user, calendar: calendar)
        let components = try #require((request.trigger as? UNCalendarNotificationTrigger)?.dateComponents)

        // 시스템처럼 기기 달력으로 읽는다. 시간대를 적으면 다른 나라에서 다른 시각에 울린다.
        let date = try #require(calendar.date(from: components))
        #expect(CalendarDay(date, in: calendar.timeZone) == christmas)
        #expect(TimeOfDay(date, in: calendar.timeZone) == evening)
        #expect(components.timeZone == nil && components.calendar == nil)
    }

    @Test("호칭 설정을 끝내기 전에는 아무것도 예약하지 않는다")
    func beforeStart() async {
        await keeper.refresh().value
        #expect(queue.requests.isEmpty)
    }

    @Test("R13 정한 날짜와 시각, 매주 같은 요일로 예약한다")
    func triggers() async {
        profile.start(nickname: .son, today: christmas)
        let todo = addTodo()
        await keeper.refresh().value

        #expect(queue.requests.count == 12)
        #expect(queue.components("item-\(todo.id)-20261225")
            == DateComponents(era: 1, year: 2026, month: 12, day: 25, hour: 19, minute: 30))
        // 시스템 달력은 일요일이 1, 토요일이 7이다.
        #expect(queue.components("regular-sundayMorning") == DateComponents(hour: 8, minute: 0, weekday: 1))
        #expect(queue.components("regular-saturdayNight") == DateComponents(hour: 22, minute: 0, weekday: 7))
        #expect(queue.components("absence") == DateComponents(era: 1, year: 2026, month: 12, day: 29, hour: 8, minute: 0))
        #expect(queue.requests["regular-sundayMorning"]?.trigger?.repeats == true)
        #expect(queue.requests["item-\(todo.id)-20261225"]?.day == christmas)
        #expect(queue.requests["weekly-report"]?.day == nil)
    }

    @Test("R13 R16 주간 평가는 할 일만 있으면 다음 월요일에 한 번, 습관이 있으면 매주 예약하고, 일정이 없으면 지운다")
    func weeklyReport() async {
        profile.start(nickname: .son, today: christmas)
        let todo = addTodo()
        await keeper.refresh().value
        #expect(queue.components("weekly-report")
            == DateComponents(era: 1, year: 2026, month: 12, day: 28, hour: 9, minute: 0))
        #expect(queue.requests["weekly-report"]?.trigger?.repeats == false)

        schedule.update {
            $0.deleteTodo(todo.id)
            return true
        }
        await keeper.refresh().value
        #expect(queue.requests["weekly-report"] == nil)

        schedule.update {
            $0.add(Habit(startDay: christmas, details: todo.details, recurrence: .timesPerWeek(3)))
            return true
        }
        await keeper.refresh().value
        // 시스템 달력은 월요일이 2다.
        #expect(queue.components("weekly-report") == DateComponents(hour: 9, minute: 0, weekday: 2))
        #expect(queue.requests["weekly-report"]?.trigger?.repeats == true)
    }

    @Test("R15 R16 일정이 바뀌면 필요 없어진 알림을 지운다")
    func removesStale() async {
        profile.start(nickname: .son, today: christmas)
        let todo = addTodo()
        await keeper.refresh().value
        #expect(queue.itemRequests.count == 1)

        schedule.update { $0.setTodoCompleted(true, todo.id) }
        await keeper.refresh().value
        #expect(queue.itemRequests.isEmpty)
        #expect(queue.requests.count == 11)
    }

    @Test("R14 성격이나 호칭을 바꾸면 예약된 알림의 문구도 바뀐다")
    func changesText() async {
        profile.start(nickname: .son, today: christmas)
        _ = addTodo("청소하기")
        await keeper.refresh().value
        #expect(queue.itemRequests.map(\.content.body) == ["아들, 조금만 치우면 금방 깨끗해져~ 음악 틀고 시작하자!"])

        profile.update {
            $0.nickname = .daughter
            $0.personality = .cool
        }
        await keeper.refresh().value
        #expect(queue.itemRequests.map(\.content.body) == ["딸, 청소해라. 바닥부터."])
    }

    @Test("R13 끈 종류의 알림은 사라지고, 다시 켜면 돌아온다")
    func settings() async {
        profile.start(nickname: .son, today: christmas)
        _ = addTodo()
        profile.update { $0.naggingSettings.isAllOn = false }
        await keeper.refresh().value
        #expect(queue.requests.isEmpty)

        profile.update { $0.naggingSettings.todos = true }
        await keeper.refresh().value
        #expect(queue.requests.count == 1)
    }

    @Test("이어서 여러 번 바꿔도 마지막 값으로 끝난다")
    func lastOneWins() async {
        profile.start(nickname: .son, today: christmas)
        for index in 0..<5 {
            _ = addTodo("할 일 \(index)")
            keeper.refresh()
        }
        schedule.update { schedule in
            for todo in schedule.todos.dropLast() { schedule.deleteTodo(todo.id) }
            return true
        }
        await keeper.refresh().value
        #expect(queue.itemRequests.map(\.content.title) == ["할 일 4"])
    }

    @Test("알림 권한이 없으면 조용히 넘어가고, 권한이 생기면 예약한다")
    func permission() async {
        profile.start(nickname: .son, today: christmas)
        queue.isAllowed = false
        await keeper.refresh().value
        #expect(queue.requests.isEmpty)
        queue.isAllowed = true
        await keeper.refresh().value
        #expect(queue.requests.count == 10)
    }
}

@Suite("알림의 버튼")
struct NaggingButtonsTests {
    private final class FakeRepository: ScheduleRepository {
        struct SaveError: Error {}
        var stored = Schedule()
        var failsToSave = false

        func load() -> Schedule { stored }

        func save(_ schedule: Schedule, replacing old: Schedule) throws {
            if failsToSave { throw SaveError() }
            stored = schedule
        }
    }

    private let queue = FakeQueue()
    private let repository = FakeRepository()
    private let navigation = AppNavigation()
    private let schedule: ScheduleStore
    private let keeper: NaggingKeeper
    private let responder: NaggingResponder

    private let todo = Todo(
        day: christmas, details: ScheduleDetails(title: "세탁소 들르기", timing: "아무 때나", reminder: evening)
    )

    init() throws {
        let container = try ModelContainer(
            for: Schema(versionedSchema: StorageSchemaV1.self),
            configurations: ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        )
        let profile = try ProfileStore(repository: SwiftDataProfileRepository(container: container))
        profile.start(nickname: .son, today: christmas)
        repository.stored = Schedule(todos: [todo])
        schedule = try ScheduleStore(repository: repository)
        // 기기의 시간대로 2026년 12월 25일 정오
        let noon = Calendar(identifier: .gregorian)
            .date(from: DateComponents(year: 2026, month: 12, day: 25, hour: 12))!
        let grades = try GradeStore(repository: SwiftDataGradeRepository(container: container))
        keeper = NaggingKeeper(profile: profile, schedule: schedule, grades: grades, queue: queue) { noon }
        let performer = ScheduleActionPerformer(schedule: schedule, naggingKeeper: keeper) { noon }
        responder = NaggingResponder(navigation: navigation, performer: { performer }, queue: queue)
    }

    /// 울린 할 일 알림. 예약한 것을 그대로 가져온다.
    private func rung() async throws -> UNNotificationRequest {
        await keeper.refresh().value
        return try #require(queue.requests[id(todo.id, on: christmas)])
    }

    private func id(_ item: ScheduleItem.ID, on day: CalendarDay) -> String {
        "item-\(item)-\(day.storageValue)"
    }

    private var statuses: [ScheduleItem.Status] {
        schedule.schedule.items(on: christmas).map(\.status)
    }

    /// 까닭을 말해 주려고 바로 띄운 알림
    private var replies: [UNNotificationRequest] {
        queue.requests.values.filter { $0.trigger == nil }
    }

    @Test("R17 할 일은 완료와 미룸, N회 습관은 완료와 건너뜀, 요일 습관은 완료 버튼이 나오고 다른 알림에는 없다")
    func buttons() async {
        let often = Habit(startDay: christmas, details: todo.details, recurrence: .timesPerWeek(1))
        let daily = Habit(startDay: christmas, details: todo.details, recurrence: .weekdays([.friday]))
        schedule.update {
            $0.add(often)
            $0.add(daily)
            return true
        }
        await keeper.refresh().value

        func titles(_ request: UNNotificationRequest?) -> [String]? {
            let category = UNNotificationCategory.naggings.first { $0.identifier == request?.content.categoryIdentifier }
            return category?.actions.map(\.title)
        }
        #expect(titles(queue.requests[id(todo.id, on: christmas)]) == ["완료", "미룸"])
        #expect(titles(queue.requests[id(often.id, on: christmas)]) == ["완료", "건너뜀"])
        #expect(titles(queue.requests[id(often.id, on: christmas.adding(days: 2))]) == ["완료"])
        #expect(titles(queue.requests[id(daily.id, on: christmas)]) == ["완료"])

        let others = queue.requests.values.filter { !$0.identifier.hasPrefix("item-") }
        #expect(others.count == 11)
        #expect(others.map(\.content.categoryIdentifier).allSatisfy { $0 == "" })
        #expect(queue.itemRequests.allSatisfy { titles($0) != nil })
    }

    @Test("R17 버튼은 앱을 화면에 띄우지 않고, 잠금을 풀라고 하지 않는다")
    func options() {
        let actions = UNNotificationCategory.naggings.flatMap(\.actions)
        #expect(actions.count == 5)
        #expect(actions.allSatisfy { $0.options == [] })
    }

    @Test("R16 R17 완료를 누르면 저장하고 예약을 다시 맞추고, 홈은 옮기지 않는다")
    func complete() async throws {
        await responder.respond(with: "complete", to: try rung())
        #expect(statuses == [.completed])
        #expect(repository.stored == schedule.schedule)
        #expect(queue.itemRequests.isEmpty)
        #expect(queue.components("absence")?.day == 29)
        #expect(replies.isEmpty)
        #expect(navigation.homeRequest == nil)
    }

    @Test("R4 R17 미룸을 누르면 다음 날 같은 시각에 알림이 예약된다")
    func postpone() async throws {
        await responder.respond(with: "postpone", to: try rung())
        #expect(statuses == [.postponed])
        let next = try #require(schedule.schedule.items(on: christmas.adding(days: 1)).first)
        #expect(queue.itemRequests.map(\.identifier) == [id(next.id, on: christmas.adding(days: 1))])
        #expect(queue.itemRequests.first?.itemID == next.id)
    }

    @Test("R16 R17 화면이 함께 다시 예약해도, 예약이 모두 끝난 뒤에 끝난다")
    func waitsForScreen() async throws {
        let request = try await rung()
        let habit = Habit(startDay: christmas, details: todo.details, recurrence: .weekdays([.friday]))
        let pressing = Task { await responder.respond(with: "complete", to: request) }
        while statuses != [.completed] { await Task.yield() }
        schedule.update {
            $0.add(habit)
            return true
        }
        keeper.refresh()
        await pressing.value
        // 금요일마다 한 번씩 50주 치
        #expect(queue.itemRequests.count == 50)
    }

    @Test("R17 할 수 없으면 바꾸지 않고, 같은 제목의 알림으로 까닭을 말한다")
    func refuses() async throws {
        let request = try await rung()
        schedule.update { $0.setTodoCompleted(true, todo.id) }
        await responder.respond(with: "postpone", to: request)
        #expect(statuses == [.completed])
        let reply = try #require(replies.first)
        #expect(replies.count == 1)
        #expect(reply.content.title == "세탁소 들르기")
        #expect(reply.content.body == "이미 완료한 일정이란다. 먼저 체크를 풀어 주렴.")
        #expect(reply.content.categoryIdentifier == "")
        #expect(reply.content.sound == nil)
        #expect(reply.day == christmas)
    }

    @Test("R17 이미 누른 대로 되어 있으면 아무 말도 하지 않는다")
    func alreadyDone() async throws {
        let request = try await rung()
        schedule.update { $0.setTodoCompleted(true, todo.id) }
        await responder.respond(with: "complete", to: request)
        #expect(statuses == [.completed])
        #expect(replies.isEmpty)
    }

    @Test("R17 저장하지 못하면 그대로 두고 알림으로 알려주고, 그 알림에서 다시 누를 수 있다")
    func saveFailure() async throws {
        repository.failsToSave = true
        await responder.respond(with: "complete", to: try rung())
        #expect(statuses == [.pending])
        #expect(!schedule.isSaveErrorPresented)
        let reply = try #require(replies.first)
        #expect(reply.content.body == "저장하지 못했단다. 잠시 뒤에 다시 해 보렴.")

        repository.failsToSave = false
        await responder.respond(with: "complete", to: reply)
        #expect(statuses == [.completed])
    }

    @Test("R17 저장된 기록을 열지 못했을 때도 저장하지 못했다고 알려준다")
    func notOpened() async throws {
        let responder = NaggingResponder(navigation: navigation, performer: { nil }, queue: queue)
        await responder.respond(with: "complete", to: try rung())
        #expect(replies.map(\.content.body) == ["저장하지 못했단다. 잠시 뒤에 다시 해 보렴."])
    }

    @Test("R14 알림을 누르면 그 날짜의 홈을 열고, 일정은 바꾸지 않는다")
    func tapsNagging() async throws {
        await responder.respond(with: UNNotificationDefaultActionIdentifier, to: try rung())
        #expect(navigation.takeHomeRequest()?.day == christmas)
        #expect(statuses == [.pending])
    }
}

@Suite("알림이 막혀 있을 때")
struct BlockedNaggingTests {
    private func blocked(
        _ form: ScheduleForm, reminder: TimeOfDay? = evening, _ settings: NaggingSettings = NaggingSettings(),
        isDenied: Bool = false
    ) -> BlockedNagging? {
        var form = form
        form.reminder = reminder
        return BlockedNagging(form, settings: settings, isDenied: isDenied)
    }

    @Test("R13 기기 설정에서 알림을 막아 뒀으면, 알림을 켠 할 일과 습관에서 알려준다")
    func denied() {
        for form in [ScheduleForm.newTodo(on: christmas), .newHabit(on: christmas)] {
            #expect(blocked(form, isDenied: true) == .byDevice)
            #expect(blocked(form, NaggingSettings(todos: false, habits: false), isDenied: true) == .byDevice)
            #expect(blocked(form, reminder: nil, isDenied: true) == nil)
            #expect(blocked(form) == nil)
        }
    }

    @Test("R13 할일 알림을 꺼 뒀으면 할 일에서만, 습관 알림을 꺼 뒀으면 습관에서만 알려준다")
    func turnedOff() {
        let todo = ScheduleForm.newTodo(on: christmas)
        let habit = ScheduleForm.newHabit(on: christmas)
        #expect(blocked(todo, NaggingSettings(todos: false)) == .bySettings)
        #expect(blocked(habit, NaggingSettings(todos: false)) == nil)
        #expect(blocked(todo, NaggingSettings(habits: false)) == nil)
        #expect(blocked(habit, NaggingSettings(habits: false)) == .bySettings)
        #expect(blocked(todo, reminder: nil, NaggingSettings(todos: false)) == nil)
        #expect(blocked(todo, NaggingSettings(weeklyReport: false, others: false)) == nil)
    }
}

@Suite("알림을 눌렀을 때")
struct AppNavigationTests {
    @Test("R14 다른 탭에 있어도 그 날짜의 홈으로 가고, 한 번만 옮긴다")
    func openHome() {
        let navigation = AppNavigation()
        navigation.tab = .my
        navigation.openHome(on: christmas)
        #expect(navigation.tab == .home)
        #expect(navigation.takeHomeRequest()?.day == christmas)
        #expect(navigation.takeHomeRequest() == nil)
    }
}
