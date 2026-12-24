import Domain
import SwiftUI

/// 앱을 켰을 때 어디서 시작할지 정한다.
///
/// 호칭 설정을 끝내지 않았으면 온보딩, 알림 권한을 아직 묻지 않았으면 알림 안내, 아니면 홈이다.
struct RootView: View {
    @Environment(ProfileStore.self) private var profileStore
    @Environment(ScheduleStore.self) private var scheduleStore
    @Environment(GradeStore.self) private var gradeStore
    @Environment(DiaryStore.self) private var diaryStore
    @Environment(TodayClock.self) private var clock
    @Environment(\.notificationPermission) private var notificationPermission
    @Environment(\.scenePhase) private var scenePhase
    /// 알림 권한을 확인하기 전에는 `nil`이다.
    @State private var needsNotificationIntro: Bool?

    let naggingKeeper: NaggingKeeper

    var body: some View {
        @Bindable var profileStore = profileStore
        @Bindable var scheduleStore = scheduleStore
        @Bindable var gradeStore = gradeStore
        @Bindable var diaryStore = diaryStore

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
            guard scenePhase == .active else { return }
            settleGrades()
            naggingKeeper.refresh()
        }
        // 앱을 켜 둔 채 월요일이 되었을 때
        .onChange(of: clock.today) {
            if scenePhase == .active { settleGrades() }
        }
        .saveErrorAlert(isPresented: $profileStore.isSaveErrorPresented)
        .saveErrorAlert(isPresented: $scheduleStore.isSaveErrorPresented)
        .saveErrorAlert(isPresented: $gradeStore.isSaveErrorPresented)
        .saveErrorAlert(isPresented: $diaryStore.isSaveErrorPresented)
    }

    private func start(nickname: Nickname) {
        profileStore.start(nickname: nickname, today: clock.today)
    }

    /// 끝난 주의 등급을 정한다. 앱을 보고 있을 때만 정해서 주간 평가를 놓치지 않게 한다. (R10)
    private func settleGrades() {
        guard let profile = profileStore.profile else { return }
        gradeStore.settle(scheduleStore.schedule, for: profile, today: clock.today)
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
