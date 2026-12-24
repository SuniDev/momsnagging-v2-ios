import Domain
import SwiftUI

/// 엄마와 자식의 얼굴. v1 그림을 쓸 수 있을 때까지 이모지를 임시로 쓴다.
enum Face {
    case mom(MomPersonality)
    /// 하루 수행률에 따라 달라지는 표정 (R8)
    case expression(MomExpression)
    case son
    case daughter
    case other

    fileprivate var emoji: String {
        switch self {
        case .mom(.warm): "😊"
        case .mom(.cool): "😐"
        case .mom(.angry): "😡"
        case .expression(.smiling): "😄"
        case .expression(.neutral): "🙂"
        case .expression(.angry): "😡"
        case .expression(.unknown): "❔"
        case .son: "👦"
        case .daughter: "👧"
        case .other: "🙂"
        }
    }
}

extension Nickname {
    var face: Face {
        switch self {
        case .son: .son
        case .daughter: .daughter
        case .custom: .other
        }
    }
}

/// 얼굴이나 아이콘 뒤에 까는 흰 동그라미
struct FloatingCircle: View {
    var body: some View {
        Circle()
            .fill(.surface)
            .shadow(color: .textPrimary.opacity(0.1), radius: 6, y: 2)
    }
}

struct FaceView: View {
    let face: Face
    var size: CGFloat = 64

    var body: some View {
        Text(verbatim: face.emoji)
            .font(.system(size: size * 0.6))
            .frame(width: size, height: size)
            .background { FloatingCircle() }
            .accessibilityHidden(true)
    }
}
