import Domain
import SwiftUI

/// 앱을 켰을 때 어디서 시작할지 정한다.
///
/// 호칭 설정을 끝내지 않았으면 온보딩, 알림 권한을 아직 묻지 않았으면 알림 안내, 아니면 홈이다.
struct RootView: View {
    @Environment(ProfileStore.self) private var profileStore
    @Environment(ScheduleStore.self) private var scheduleStore
    @Environment(TodayClock.self) private var clock
    @Environment(\.notificationPermission) private var notificationPermission
    @Environment(\.scenePhase) private var scenePhase
    /// 알림 권한을 확인하기 전에는 `nil`이다.
    @State private var needsNotificationIntro: Bool?

    let naggingKeeper: NaggingKeeper

    var body: some View {
        @Bindable var profileStore = profileStore
        @Bindable var scheduleStore = scheduleStore

        Group {
            if profileStore.profile == nil {
                StartView(onFinish: start)
            } else {
                switch needsNotificationIntro {
                case true?: NotificationIntroView(onContinue: askNotificationPermission)
                case false?: MainTabView()
                case nil: Color.surface.ignoresSafeArea()
                }
            }
        }
        .tint(.brand)
        .task {
            // 알림을 묻기 전에 앱을 껐다면 다시 묻는다.
            needsNotificationIntro = await notificationPermission.isUndetermined()
        }
        // 예약한 알림을 늘 지금 값에 맞춘다. (R16)
        .onChange(of: profileStore.profile) { naggingKeeper.refresh() }
        .onChange(of: scheduleStore.schedule) { naggingKeeper.refresh() }
        .onChange(of: scenePhase, initial: true) {
            if scenePhase == .active { naggingKeeper.refresh() }
        }
        .saveErrorAlert(isPresented: $profileStore.isSaveErrorPresented)
        .saveErrorAlert(isPresented: $scheduleStore.isSaveErrorPresented)
    }

    private func start(nickname: Nickname) {
        profileStore.start(nickname: nickname, today: clock.today)
    }

    private func askNotificationPermission() async {
        await notificationPermission.request()
        needsNotificationIntro = false
        naggingKeeper.refresh()
    }
}

private extension View {
    func saveErrorAlert(isPresented: Binding<Bool>) -> some View {
        alert("저장하지 못했단다. 잠시 뒤에 다시 해 보렴.", isPresented: isPresented) {
            Button("확인") {}
        }
    }
}
