import SwiftData
import SwiftUI

@main
struct MomsNaggingApp: App {
    /// 저장된 기록을 열지 못하면 `nil`이다. 기록을 지우지 않고 알려주기만 한다.
    @State private var profileStore = try? ProfileStore(
        repository: SwiftDataProfileRepository(container: .momsNagging())
    )

    var body: some Scene {
        WindowGroup {
            if let profileStore {
                RootView(notificationPermission: SystemNotificationPermission())
                    .environment(profileStore)
            } else {
                StorageErrorView()
            }
        }
    }
}
