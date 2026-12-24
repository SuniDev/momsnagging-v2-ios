import Domain
import SwiftUI

/// 일정을 완료하거나 일기를 썼을 때 엄마가 짧게 하는 말
struct MomWord: Equatable {
    /// 같은 말이 이어서 떠도 새 말로 본다.
    private let id = UUID()
    let personality: MomPersonality
    let text: String

    init(_ profile: UserProfile, _ text: (MomPersonality, String) -> LocalizedStringResource) {
        personality = profile.personality
        self.text = String(localized: text(profile.personality, profile.nickname.text))
    }

    static func praise(_ profile: UserProfile) -> MomWord {
        MomWord(profile) { $0.praise(for: $1) }
    }

    static func diaryThanks(_ profile: UserProfile) -> MomWord {
        MomWord(profile) { $0.diaryThanks(for: $1) }
    }
}

struct MomToast: View {
    let word: MomWord

    var body: some View {
        HStack(spacing: 12) {
            FaceView(face: .mom(word.personality), size: 36)
            Text(verbatim: word.text)
                .font(.app(.bodyStrong))
                .foregroundStyle(.surface)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background(.textPrimary.opacity(0.85), in: .rect(cornerRadius: 16))
        .allowsHitTesting(false)
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .onChange(of: word, initial: true) {
            AccessibilityNotification.Announcement(word.text).post()
        }
    }
}

extension View {
    /// 말이 새로 뜨면 진동을 주고, 잠시 뒤에 저절로 사라지게 한다.
    func momWordTiming(_ word: Binding<MomWord?>) -> some View {
        animation(.snappy, value: word.wrappedValue)
            .sensoryFeedback(.success, trigger: word.wrappedValue) { _, new in new != nil }
            .task(id: word.wrappedValue) {
                guard word.wrappedValue != nil, (try? await Task.sleep(for: .seconds(2.5))) != nil else { return }
                word.wrappedValue = nil
            }
    }
}
