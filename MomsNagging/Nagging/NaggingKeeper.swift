import Domain
import Foundation
import UserNotifications

/// 예약해 둔 알림. 앱에서는 시스템 알림 센터이고, 테스트에서는 가짜를 쓴다.
protocol NaggingQueue {
    func pendingIDs() async -> Set<String>
    func remove(_ ids: Set<String>)
    /// 같은 id로 예약한 것이 있으면 바꾼다.
    func add(_ request: UNNotificationRequest) async throws
}

struct SystemNaggingQueue: NaggingQueue {
    private var center: UNUserNotificationCenter { .current() }

    func pendingIDs() async -> Set<String> {
        await Set(center.pendingNotificationRequests().map(\.identifier))
    }

    func remove(_ ids: Set<String>) {
        center.removePendingNotificationRequests(withIdentifiers: Array(ids))
    }

    func add(_ request: UNNotificationRequest) async throws {
        try await center.add(request)
    }
}

/// 예약한 알림을 지금 일정과 성적, 호칭, 성격, 알림 설정에 맞춘다. (R16)
final class NaggingKeeper {
    private let profile: ProfileStore
    private let schedule: ScheduleStore
    private let grades: GradeStore
    private let queue: any NaggingQueue
    private let now: () -> Date
    private var latest: Task<Void, Never>?

    init(
        profile: ProfileStore, schedule: ScheduleStore, grades: GradeStore,
        queue: any NaggingQueue = SystemNaggingQueue(), now: @escaping () -> Date = { .now }
    ) {
        self.profile = profile
        self.schedule = schedule
        self.grades = grades
        self.queue = queue
        self.now = now
    }

    /// 이어서 여러 번 불러도 마지막에 부른 때의 값으로 끝난다.
    @discardableResult
    func refresh() -> Task<Void, Never> {
        let previous = latest
        previous?.cancel()
        let task = Task {
            await previous?.value
            await replace(with: requests())
        }
        latest = task
        return task
    }

    /// 다시 예약하고 끝날 때까지 기다린다. 기다리는 사이에 화면이 또 불렀으면 그것까지 기다린다.
    func refreshAndWait() async {
        var task = refresh()
        await task.value
        while let latest, latest != task {
            task = latest
            await task.value
        }
    }

    private func requests() -> [UNNotificationRequest] {
        guard let profile = profile.profile else { return [] }
        let now = now()
        return schedule.schedule
            .naggings(
                profile.naggingSettings, grades: grades.book, installedOn: profile.installedDay,
                today: CalendarDay(now, in: .autoupdatingCurrent), time: TimeOfDay(now, in: .autoupdatingCurrent)
            )
            .map { UNNotificationRequest($0, for: profile) }
    }

    private func replace(with requests: [UNNotificationRequest]) async {
        // 모두 지우고 다시 넣으면 중간에 앱이 꺼졌을 때 알림이 사라지므로, 없어질 것만 지운다.
        await queue.remove(queue.pendingIDs().subtracting(requests.map(\.identifier)))
        for request in requests {
            if Task.isCancelled { return }
            // 알림 권한이 없으면 실패한다. 권한이 생긴 뒤 다시 예약하므로 알리지 않는다.
            try? await queue.add(request)
        }
    }
}

extension UNNotificationRequest {
    /// 알림을 눌렀을 때 열 날짜와, 버튼을 눌렀을 때 바꿀 일정을 담아 두는 이름
    private static let dayKey = "day"
    private static let itemKey = "item"

    /// - Parameter calendar: 기기에서 쓰는 달력
    convenience init(_ nagging: Nagging, for profile: UserProfile, calendar: Calendar = .current) {
        let text = NaggingText(nagging, for: profile)
        let content = UNMutableNotificationContent()
        content.title = text.title
        content.body = text.body
        content.sound = .default

        let id: String
        switch (nagging.reason, nagging.moment) {
        case (.item(let itemID, _), .once(let day, _)):
            id = "item-\(itemID)-\(day.storageValue)"
            content.userInfo = [Self.dayKey: day.storageValue, Self.itemKey: itemID.uuidString]
            content.categoryIdentifier = UNNotificationCategory.identifier(for: nagging.actions)
        case (.item(let itemID, _), .everyWeek):
            id = "item-\(itemID)"
        case (.weeklyReport, _):
            id = "weekly-report"
        case (.regular(let regular), _):
            id = "regular-\(regular.rawValue)"
        case (.absence, _):
            id = "absence"
        }
        self.init(identifier: id, content: content, trigger: UNCalendarNotificationTrigger(nagging.moment, calendar))
    }

    /// 일정 알림이면 그 일정의 날짜
    var day: CalendarDay? {
        (content.userInfo[Self.dayKey] as? Int).flatMap(CalendarDay.init(storageValue:))
    }

    /// 일정 알림이면 그 일정
    var itemID: ScheduleItem.ID? {
        (content.userInfo[Self.itemKey] as? String).flatMap(UUID.init(uuidString:))
    }
}

private extension UNCalendarNotificationTrigger {
    /// 시간대를 적지 않아서, 다른 나라에 가도 그곳의 같은 시각에 울린다. (R1)
    convenience init(_ moment: Nagging.Moment, _ calendar: Calendar) {
        switch moment {
        case .once(let day, let time):
            var gregorian = Calendar(identifier: .gregorian)
            gregorian.timeZone = calendar.timeZone
            let components = DateComponents(
                year: day.year, month: day.month, day: day.day, hour: time.hour, minute: time.minute
            )
            // 시스템은 기기 달력의 연도로 읽는다. 불교력이면 2026년을 과거로 알고 울리지 않아서 바꿔 넣는다.
            let localized = gregorian.date(from: components).map {
                calendar.dateComponents([.era, .year, .month, .day, .hour, .minute], from: $0)
            }
            self.init(dateMatching: localized ?? components, repeats: false)
        case .everyWeek(let weekday, let time):
            // 시스템 달력은 일요일이 1, 토요일이 7이다.
            self.init(
                dateMatching: DateComponents(
                    hour: time.hour, minute: time.minute, weekday: weekday.rawValue % 7 + 1
                ),
                repeats: true
            )
        }
    }
}
