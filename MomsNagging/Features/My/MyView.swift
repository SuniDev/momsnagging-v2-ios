import Domain
import SwiftUI

struct MyView: View {
    @Environment(ProfileStore.self) private var profileStore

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
                NavigationLink("색 · 글꼴") {
                    DesignCatalogView()
                }
            }
            #endif
        }
    }
}
