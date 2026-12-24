import Domain
import SwiftUI

/// 글자 수가 정해진 한 줄 입력칸
///
/// 한글을 조합하는 중에 글자를 자르면 입력이 깨져서, 넘쳐도 그대로 두고 빨간색으로 알려준다.
struct LimitedTextField: View {
    let placeholder: LocalizedStringResource
    @Binding var text: LimitedText
    @FocusState.Binding var isFocused: Bool

    var body: some View {
        HStack(spacing: 8) {
            TextField(text: $text.input) {
                Text(placeholder)
                    .foregroundStyle(.textTertiary)
            }
            .font(.app(.body))
            .foregroundStyle(.textPrimary)
            .focused($isFocused)
            .submitLabel(.done)

            if isFocused, !text.input.isEmpty {
                Button("지우기", systemImage: "xmark.circle.fill") { text.input = "" }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.plain)
                    .foregroundStyle(.textDisabled)
            }
        }
        .padding(14)
        // 지우기 버튼이 나타나도 높이가 바뀌지 않게 한다.
        .frame(minHeight: 52)
        .background(.surface, in: .rect(cornerRadius: 10))
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .stroke(text.isTooLong ? .danger : isFocused ? .textSecondary : .outline)
        }
        .contentShape(.rect)
        .onTapGesture { isFocused = true }
    }
}

/// 쓴 글자 수. 예: `3/30`
struct TextCount: View {
    let text: LimitedText

    var body: some View {
        Text(verbatim: "\(text.count)/\(text.limit)")
            .font(.app(.label))
            .foregroundStyle(text.isTooLong ? .danger : .textSecondary)
            .monospacedDigit()
            .accessibilityLabel("\(text.limit)자 중 \(text.count)자")
    }
}
