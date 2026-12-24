import Domain
import SwiftUI

/// 일정을 완료했을 때 잠깐 뜨는 칭찬
struct Praise: Equatable {
    /// 같은 칭찬이 이어서 떠도 새 칭찬으로 본다.
    private let id = UUID()
    let personality: MomPersonality
    let text: String

    init(_ profile: UserProfile) {
        personality = profile.personality
        text = String(localized: profile.personality.praise(for: profile.nickname.text))
    }
}

struct PraiseToast: View {
    let praise: Praise

    var body: some View {
        HStack(spacing: 12) {
            FaceView(face: .mom(praise.personality), size: 36)
            Text(verbatim: praise.text)
                .font(.app(.bodyStrong))
                .foregroundStyle(.surface)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background(.textPrimary.opacity(0.85), in: .rect(cornerRadius: 16))
        .allowsHitTesting(false)
        .onChange(of: praise, initial: true) {
            AccessibilityNotification.Announcement(praise.text).post()
        }
    }
}
