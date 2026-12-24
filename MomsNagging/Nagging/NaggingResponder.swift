import Domain
import UserNotifications

/// 알림이 왔을 때와 알림을 눌렀을 때 할 일
final class NaggingResponder: NSObject, UNUserNotificationCenterDelegate {
    private let navigation: AppNavigation

    init(navigation: AppNavigation) {
        self.navigation = navigation
    }

    /// 앱을 보고 있을 때도 알림을 보여준다.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter, willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    /// 일정 알림이면 그 날짜의 홈을, 아니면 오늘의 홈을 연다. (R14)
    func userNotificationCenter(
        _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse
    ) async {
        navigation.openHome(on: response.notification.request.day)
    }
}
