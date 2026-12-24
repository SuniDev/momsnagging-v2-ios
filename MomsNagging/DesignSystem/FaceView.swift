import Domain
import SwiftUI

/// 엄마와 자식의 얼굴. v1 그림을 쓸 수 있을 때까지 이모지를 임시로 쓴다.
enum Face {
    case mom(MomPersonality)
    case son
    case daughter
    case other

    fileprivate var emoji: String {
        switch self {
        case .mom(.warm): "😊"
        case .mom(.cool): "😐"
        case .mom(.angry): "😡"
        case .son: "👦"
        case .daughter: "👧"
        case .other: "🙂"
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
