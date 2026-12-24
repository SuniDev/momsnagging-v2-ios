import SwiftUI

/// 다른 화면으로 가는 한 줄. `NavigationLink`나 `Button` 안에 넣어 쓴다.
struct MenuRow: View {
    let title: LocalizedStringResource

    var body: some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.app(.body))
                .foregroundStyle(.textPrimary)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.app(.label))
                .foregroundStyle(.textTertiary)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 18)
        .contentShape(.rect)
    }
}
