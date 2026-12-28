import Domain
import UserNotifications

/// 알림이 왔을 때와 알림이나 그 버튼을 눌렀을 때 할 일
final class NaggingResponder: NSObject, UNUserNotificationCenterDelegate {
    private let navigation: AppNavigation
    /// 버튼을 누를 때마다 부른다. 저장된 기록을 열지 못했으면 `nil`을 돌려준다.
    private let performer: () -> ScheduleActionPerformer?
    private let queue: any NaggingQueue

    init(
        navigation: AppNavigation, performer: @escaping () -> ScheduleActionPerformer?,
        queue: any NaggingQueue = SystemNaggingQueue()
    ) {
        self.navigation = navigation
        self.performer = performer
        self.queue = queue
    }

    /// 앱을 보고 있을 때도 알림을 보여준다.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter, willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse
    ) async {
        await respond(with: response.actionIdentifier, to: response.notification.request)
    }

    /// 버튼을 눌렀으면 앱을 띄우지 않고 그 동작을 한다. (R17)
    /// 알림을 눌렀으면 일정 알림은 그 날짜의 홈을, 다른 알림은 오늘의 홈을 연다. (R14)
    func respond(with actionID: String, to request: UNNotificationRequest) async {
        guard let action = ScheduleAction(rawValue: actionID), let itemID = request.itemID, let day = request.day else {
            navigation.openHome(on: request.day)
            return
        }
        do {
            guard let performer = performer() else { throw StorageError.notOpened }
            try await performer.perform(action, itemID, on: day)
        } catch {
            try? await queue.add(UNNotificationRequest(refusing: request, because: error))
        }
    }
}
