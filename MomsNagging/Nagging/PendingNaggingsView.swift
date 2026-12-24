#if DEBUG
import SwiftUI
import UserNotifications

/// 예약된 알림을 모두 보여주는 개발용 화면. 출시 빌드에는 들어가지 않는다.
struct PendingNaggingsView: View {
    @State private var requests: [UNNotificationRequest] = []

    var body: some View {
        List(requests, id: \.identifier) { request in
            VStack(alignment: .leading, spacing: 4) {
                if let date = (request.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate() {
                    Text(date, format: .dateTime.month().day().weekday().hour().minute())
                        .font(.app(.caption))
                        .foregroundStyle(.textSecondary)
                }
                Text(verbatim: request.content.title)
                    .font(.app(.bodyStrong))
                Text(verbatim: request.content.body)
                    .font(.app(.label))
            }
        }
        .navigationTitle(Text(verbatim: "예약된 알림 \(requests.count)개"))
        .task {
            let trigger = { (request: UNNotificationRequest) in
                (request.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate() ?? .distantFuture
            }
            requests = await UNUserNotificationCenter.current().pendingNotificationRequests()
                .sorted { trigger($0) < trigger($1) }
        }
    }
}
#endif
