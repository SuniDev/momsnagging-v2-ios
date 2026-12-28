import Domain
import SwiftUI

/// 엄마와 자식의 얼굴
enum Face {
    case mom(MomPersonality)
    /// 하루 수행률에 따라 달라지는 표정 (R8)
    case expression(MomExpression)
    case winkingMom
    case son
    case daughter
    case other

    fileprivate var image: ImageResource {
        switch self {
        case .mom(.warm), .expression(.neutral): .momWarm
        case .mom(.cool): .momCool
        case .mom(.angry), .expression(.angry): .momAngry
        case .expression(.smiling): .momHappy
        case .expression(.unknown), .expression(.undecided): .momUnknown
        case .winkingMom: .momWink
        case .son: .son
        case .daughter: .daughter
        case .other: .other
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

struct FaceView: View {
    let face: Face
    var size: CGFloat = 64

    var body: some View {
        Image(face.image)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}
