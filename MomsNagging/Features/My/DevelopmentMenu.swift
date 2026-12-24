#if DEBUG
import Domain
import SwiftUI

/// 확인용 메뉴. 출시 빌드에는 들어가지 않는다.
struct DevelopmentMenu: View {
    @Environment(ProfileStore.self) private var profileStore
    @Environment(ScheduleStore.self) private var scheduleStore
    @Environment(TodayClock.self) private var clock

    var body: some View {
        Menu {
            NavigationLink {
                DesignCatalogView()
            } label: {
                Text(verbatim: "색 · 글꼴 · 그림")
            }
            NavigationLink {
                PendingNaggingsView()
            } label: {
                Text(verbatim: "예약된 알림")
            }
            Button {
                scheduleStore.update {
                    $0.addSamples(today: clock.today)
                    return true
                }
            } label: {
                Text(verbatim: "예시 일정 넣기")
            }
            Button(action: startSixWeeksAgo) {
                Text(verbatim: "6주 전에 시작한 것으로 하기")
            }
        } label: {
            Text(verbatim: "개발용")
        }
    }

    /// 성적표와 주간 평가를 확인하는 예시. 앱을 다시 열면 등급이 정해진다.
    private func startSixWeeksAgo() {
        let start = clock.today.startOfWeek.adding(days: -42)
        profileStore.update {
            $0 = UserProfile(
                installedDay: start, nickname: $0.nickname, resolution: $0.resolution,
                personality: $0.personality, naggingSettings: $0.naggingSettings
            )
        }
        scheduleStore.update {
            $0.addHistory(from: start, today: clock.today)
            return true
        }
    }
}
#endif
