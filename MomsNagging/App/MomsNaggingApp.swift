import BackgroundTasks
import SwiftData
import SwiftUI
import UserNotifications

@main
struct MomsNaggingApp: App {
    /// 저장된 기록을 열지 못하면 `nil`이다. 기록을 지우지 않고 알려주기만 한다.
    @State private var stores: AppStores?
    @State private var clock = TodayClock()
    @State private var navigation: AppNavigation
    @Environment(\.scenePhase) private var scenePhase
    private let naggingResponder: NaggingResponder

    init() {
        let stores = try? AppStores(container: .momsNagging())
        _stores = State(initialValue: stores)
        let navigation = AppNavigation()
        _navigation = State(initialValue: navigation)
        naggingResponder = NaggingResponder(navigation: navigation, performer: stores?.scheduleActionPerformer)
        // 알림이나 버튼을 눌러 앱이 켜질 때 놓치지 않으려면 앱이 다 켜지기 전에 정해야 한다.
        let center = UNUserNotificationCenter.current()
        center.delegate = naggingResponder
        center.setNotificationCategories(UNNotificationCategory.naggings)
    }

    var body: some Scene {
        WindowGroup {
            if let stores {
                RootView(naggingKeeper: stores.naggingKeeper)
                    .environment(stores.profile)
                    .environment(stores.schedule)
                    .environment(stores.grades)
                    .environment(stores.diaries)
                    .environment(clock)
                    .environment(navigation)
                    .environment(\.eraseEverything) { try eraseEverything(stores) }
                    // 자정이 지나거나 시간대가 바뀌면 온다.
                    .onReceive(
                        NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)
                    ) { _ in clock.refresh() }
            } else {
                StorageErrorView()
            }
        }
        .onChange(of: scenePhase) {
            clock.refresh()
            if scenePhase == .background { BackgroundRefresh.schedule() }
        }
        .backgroundTask(.appRefresh(BackgroundRefresh.id)) {
            await refreshInBackground()
        }
    }

    private func eraseEverything(_ stores: AppStores) throws {
        // 프로필이 사라지면 예약한 알림도 지워진다. (R16)
        try stores.eraseAll()
        AppSetting.eraseAll()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        navigation.tab = .home
    }

    /// 앱을 열지 않아도 며칠 뒤 알림이 이어지게 다시 예약한다. (R16)
    private func refreshInBackground() async {
        BackgroundRefresh.schedule()
        await stores?.naggingKeeper.refresh().value
    }
}

/// 하루에 한 번쯤 백그라운드에서 잠깐 깨어나는 일. 언제 깨울지는 iOS가 정한다.
private enum BackgroundRefresh {
    static let id = "\(Bundle.main.bundleIdentifier ?? "").refresh"

    static func schedule() {
        let request = BGAppRefreshTaskRequest(identifier: id)
        request.earliestBeginDate = .now.addingTimeInterval(12 * 60 * 60)
        // 사용자가 백그라운드 새로 고침을 꺼 두면 실패한다. 앱을 열 때 다시 예약하므로 그대로 둔다.
        try? BGTaskScheduler.shared.submit(request)
    }
}

/// 화면이 함께 쓰는 값들. 모두 같은 저장 파일을 쓴다.
private struct AppStores {
    let profile: ProfileStore
    let schedule: ScheduleStore
    let grades: GradeStore
    let diaries: DiaryStore
    let naggingKeeper: NaggingKeeper
    let scheduleActionPerformer: ScheduleActionPerformer
    private let container: ModelContainer

    init(container: ModelContainer) throws {
        self.container = container
        profile = try ProfileStore(repository: SwiftDataProfileRepository(container: container))
        schedule = try ScheduleStore(repository: SwiftDataScheduleRepository(container: container))
        grades = try GradeStore(repository: SwiftDataGradeRepository(container: container))
        diaries = try DiaryStore(repository: SwiftDataDiaryRepository(container: container))
        naggingKeeper = NaggingKeeper(profile: profile, schedule: schedule, grades: grades)
        scheduleActionPerformer = ScheduleActionPerformer(schedule: schedule, naggingKeeper: naggingKeeper)
    }

    func eraseAll() throws {
        try container.mainContext.eraseAll()
        try profile.reload()
        try schedule.reload()
        try grades.reload()
        try diaries.reload()
    }
}
