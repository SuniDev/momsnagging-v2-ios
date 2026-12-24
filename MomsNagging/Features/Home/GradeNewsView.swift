import Domain
import SwiftUI

/// 주간 평가와 새 상장을 알려주는 창. 어디를 눌러도 사라진다. (R10, R11)
struct GradeNewsView: View {
    let news: GradeNews
    let profile: UserProfile
    let onClose: () -> Void

    @AccessibilityFocusState private var isFocused: Bool

    var body: some View {
        ZStack {
            Color.textPrimary.opacity(0.5)
                .ignoresSafeArea()
                .accessibilityHidden(true)
            ViewThatFits(in: .vertical) {
                card
                ScrollView { card }
            }
            .padding(32)
        }
        .contentShape(.rect)
        .onTapGesture(perform: onClose)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, onClose)
        .onChange(of: news, initial: true) { isFocused = true }
        .sensoryFeedback(.success, trigger: news)
    }

    private var card: some View {
        VStack(spacing: 24) {
            VStack(spacing: 20) {
                Text(title)
                    .font(.app(.title))
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($isFocused)
                switch news {
                case .lastWeek(let grade):
                    GradeBadge(grade: grade)
                    HStack(spacing: 8) {
                        FaceView(face: .mom(profile.personality), size: 56)
                        SpeechBubble {
                            Text(profile.personality.comment(on: grade, for: profile.nickname.text))
                                .font(.app(.body))
                        }
                    }
                case .award(let award):
                    AwardBadge(award: award, nickname: profile.nickname, size: 180)
                    Text(award.name(for: profile.nickname))
                        .font(.app(.bodyStrong))
                }
            }
            .foregroundStyle(.textPrimary)
            .multilineTextAlignment(.center)
            Button("닫기", action: onClose)
                .buttonStyle(.primary)
        }
        .padding(28)
        .frame(maxWidth: 360)
        .background(.surface, in: .rect(cornerRadius: 24))
        .id(news)
        .transition(.scale(scale: 0.9).combined(with: .opacity))
    }

    private var title: LocalizedStringResource {
        switch news {
        case .lastWeek: "지난주 성적표"
        case .award: "새 상장을 받았단다!"
        }
    }
}
