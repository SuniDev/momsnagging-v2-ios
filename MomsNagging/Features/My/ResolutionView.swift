import Domain
import SwiftUI

/// 각오 한마디를 쓰는 창
struct ResolutionView: View {
    @Environment(ProfileStore.self) private var profileStore
    @Environment(AppNavigation.self) private var navigation
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var text: LimitedText
    @FocusState private var isTyping: Bool
    private let initial: String?

    init(resolution: String?) {
        _text = State(initialValue: LimitedText(resolution ?? "", limit: UserProfile.resolutionLimit))
        initial = resolution
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text(initial == nil ? "각오 한마디 적어 볼래?" : "다른 각오를 생각해 보겠니?")
                    .font(.app(.heading))
                    .foregroundStyle(.textPrimary)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .trailing, spacing: 8) {
                    TextCount(text: text)
                    LimitedTextField(placeholder: UserProfile.defaultResolution, text: $text, isFocused: $isTyping)
                }
                Button(action: save) {
                    Text("이렇게 할게요!")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primary)
                .disabled(text.isTooLong)
            }
            .padding(24)
            .padding(.top, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(.surface)
        .presentationDetents(dynamicTypeSize.isAccessibilitySize ? [.large] : [.height(320), .large])
        .presentationDragIndicator(.visible)
        .onAppear { isTyping = true }
        // 창을 연 채 알림을 누르면 홈을 가린다. 쓰던 글이 있으면 지우지 않고 그대로 둔다. (R14)
        .onChange(of: navigation.tab) {
            if text.text == initial ?? "" { dismiss() }
        }
    }

    private func save() {
        profileStore.update { _ = $0.setResolution(text) }
        dismiss()
    }
}
