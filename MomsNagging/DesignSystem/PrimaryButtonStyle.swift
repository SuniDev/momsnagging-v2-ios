import SwiftUI

/// 화면에서 가장 중요한 행동 하나에 쓰는 버튼
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.app(.heading))
            .foregroundStyle(.surface)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 32)
            .padding(.vertical, 18)
            .background(isEnabled ? .brand : .textDisabled, in: .rect(cornerRadius: 28))
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(.rect(cornerRadius: 28))
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
}
