import SwiftUI

/// 누를 수 없을 때도 흐려지지 않는 버튼. 누를 수 없는 이유를 색이나 기호로 따로 보여줄 때 쓴다.
struct SteadyButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.6 : 1)
    }
}

extension ButtonStyle where Self == SteadyButtonStyle {
    static var steady: SteadyButtonStyle { SteadyButtonStyle() }
}
