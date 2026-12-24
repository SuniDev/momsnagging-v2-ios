import Domain
import SwiftUI

struct MyView: View {
    @Environment(ProfileStore.self) private var profileStore
    #if DEBUG
    @Environment(ScheduleStore.self) private var scheduleStore
    @Environment(TodayClock.self) private var clock
    #endif

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 40) {
                    if let profile = profileStore.profile {
                        PersonalityPicker(
                            selection: profile.personality,
                            nickname: profile.nickname,
                            onSelect: { personality in profileStore.update { $0.personality = personality } }
                        )
                    }
                    NavigationLink {
                        NaggingSettingsView()
                    } label: {
                        MenuRow(title: "알림 설정")
                    }
                    ComingSoonView(stage: 8)
                }
                .padding(24)
            }
            .background(.surface)
            .screenTitle("마이")
            #if DEBUG
            .toolbar {
                Menu {
                    NavigationLink("색 · 글꼴") {
                        DesignCatalogView()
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
            #endif
        }
    }

    #if DEBUG
    /// 성적표와 주간 평가를 확인하는 예시. 앱을 다시 열면 등급이 정해진다.
    private func startSixWeeksAgo() {
        let start = clock.today.startOfWeek.adding(days: -42)
        profileStore.update {
            $0 = UserProfile(
                installedDay: start, nickname: $0.nickname, personality: $0.personality,
                naggingSettings: $0.naggingSettings
            )
        }
        scheduleStore.update {
            $0.addHistory(from: start, today: clock.today)
            return true
        }
    }
    #endif
}
