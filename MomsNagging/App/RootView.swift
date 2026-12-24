import Domain
import SwiftUI

/// 앱을 켰을 때 어디서 시작할지 정한다.
///
/// 호칭 설정을 끝내지 않았으면 온보딩, 알림 권한을 아직 묻지 않았으면 알림 안내, 아니면 홈이다.
struct RootView: View {
    @Environment(ProfileStore.self) private var profileStore
    /// 알림 권한을 확인하기 전에는 `nil`이다.
    @State private var needsNotificationIntro: Bool?

    let notificationPermission: any NotificationPermission

    var body: some View {
        @Bindable var profileStore = profileStore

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
        .alert("저장하지 못했단다. 잠시 뒤에 다시 해 보렴.", isPresented: $profileStore.isSaveErrorPresented) {
            Button("확인") {}
        }
    }

    private func start(nickname: Nickname) {
        profileStore.start(nickname: nickname, today: CalendarDay(.now, in: .current))
    }

    private func askNotificationPermission() async {
        await notificationPermission.request()
        needsNotificationIntro = false
    }
}
