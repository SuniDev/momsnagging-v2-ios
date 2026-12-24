import Domain
import SwiftUI

struct MyView: View {
    @Environment(ProfileStore.self) private var profileStore

    @State private var isWritingResolution = false
    @State private var isSettingNickname = false

    var body: some View {
        NavigationStack {
            ScrollView {
                if let profile = profileStore.profile {
                    VStack(spacing: 0) {
                        header(profile)
                        Divider()
                        Button { isSettingNickname = true } label: { MenuRow(title: "호칭 설정") }
                        Divider()
                        PersonalityPicker(
                            selection: profile.personality,
                            nickname: profile.nickname,
                            onSelect: { personality in profileStore.update { $0.personality = personality } }
                        )
                        .padding(.vertical, 24)
                        Divider()
                        NavigationLink {
                            NaggingSettingsView()
                        } label: {
                            MenuRow(title: "알림 설정")
                        }
                        Divider()
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }
            }
            .background(.surface)
            .screenTitle("마이")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Label("설정", systemImage: "gearshape")
                    }
                    .tint(.textPrimary)
                }
            }
            .navigationDestination(isPresented: $isSettingNickname) {
                NicknameView(current: profileStore.profile?.nickname) { nickname in
                    profileStore.update { $0.nickname = nickname }
                    isSettingNickname = false
                }
                .toolbarVisibility(.hidden, for: .tabBar)
            }
            .sheet(isPresented: $isWritingResolution) {
                ResolutionView(resolution: profileStore.profile?.resolution)
            }
            #if DEBUG
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { DevelopmentMenu() }
            }
            #endif
        }
    }

    private func header(_ profile: UserProfile) -> some View {
        VStack(spacing: 12) {
            FaceView(face: profile.nickname.face, size: 84)
            Text(verbatim: profile.nickname.text)
                .font(.app(.title))
                .foregroundStyle(.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Button { isWritingResolution = true } label: {
                HStack(spacing: 6) {
                    Text(verbatim: profile.resolution ?? String(localized: UserProfile.defaultResolution))
                        .multilineTextAlignment(.center)
                    Image(systemName: "square.and.pencil")
                        .accessibilityHidden(true)
                }
                .font(.app(.label))
                .foregroundStyle(.textSecondary)
                .frame(minHeight: 44)
                .contentShape(.rect)
            }
            .accessibilityHint("각오 한마디 바꾸기")
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }
}
