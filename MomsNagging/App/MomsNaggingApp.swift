import SwiftData
import SwiftUI

@main
struct MomsNaggingApp: App {
    /// 저장된 기록을 열지 못하면 `nil`이다. 기록을 지우지 않고 알려주기만 한다.
    @State private var stores = try? AppStores(container: .momsNagging())
    @State private var clock = TodayClock()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            if let stores {
                RootView(notificationPermission: SystemNotificationPermission())
                    .environment(stores.profile)
                    .environment(stores.schedule)
                    .environment(clock)
                    // 자정이 지나거나 시간대가 바뀌면 온다.
                    .onReceive(
                        NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)
                    ) { _ in clock.refresh() }
            } else {
                StorageErrorView()
            }
        }
        .onChange(of: scenePhase) { clock.refresh() }
    }
}

/// 화면이 함께 쓰는 값들. 모두 같은 저장 파일을 쓴다.
private struct AppStores {
    let profile: ProfileStore
    let schedule: ScheduleStore

    init(container: ModelContainer) throws {
        profile = try ProfileStore(repository: SwiftDataProfileRepository(container: container))
        schedule = try ScheduleStore(repository: SwiftDataScheduleRepository(container: container))
    }
}
