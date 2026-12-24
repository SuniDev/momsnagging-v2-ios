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
                            onSelect: profileStore.changePersonality
                        )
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
                    Button {
                        scheduleStore.update {
                            $0.addSamples(today: clock.today)
                            return true
                        }
                    } label: {
                        Text(verbatim: "예시 일정 넣기")
                    }
                } label: {
                    Text(verbatim: "개발용")
                }
            }
            #endif
        }
    }
}
