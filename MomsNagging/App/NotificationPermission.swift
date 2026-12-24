import SwiftUI
import UserNotifications

protocol NotificationPermission {
    /// 아직 허용도 거절도 하지 않았는지
    func isUndetermined() async -> Bool
    /// 기기 설정에서 알림을 막아 뒀는지
    func isDenied() async -> Bool
    /// 시스템 창으로 묻고, 사용자가 고를 때까지 기다린다.
    func request() async
}

struct SystemNotificationPermission: NotificationPermission {
    func isUndetermined() async -> Bool {
        await status() == .notDetermined
    }

    func isDenied() async -> Bool {
        await status() == .denied
    }

    func request() async {
        // 거절해도 앱은 그대로 쓸 수 있어서 결과를 따로 다루지 않는다.
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
    }

    private func status() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }
}

extension EnvironmentValues {
    @Entry var notificationPermission: any NotificationPermission = SystemNotificationPermission()
}
