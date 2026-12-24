import Domain
import SwiftUI

/// 글자 수가 정해진 입력칸
///
/// 한글을 조합하는 중에 글자를 자르면 입력이 깨져서, 넘쳐도 그대로 두고 빨간색으로 알려준다.
struct LimitedTextField: View {
    let placeholder: LocalizedStringResource
    @Binding var text: LimitedText
    @FocusState.Binding var isFocused: Bool
    /// 여러 줄을 쓰는 칸이면 처음부터 이만큼 높게 보여준다. 비우면 한 줄만 쓴다.
    var minLines: Int?
    /// 키보드에서 다음을 눌렀을 때. 비우면 완료 버튼이 나온다.
    var onNext: (() -> Void)?

    var body: some View {
        HStack(spacing: 8) {
            TextField(text: $text.input, axis: minLines == nil ? .horizontal : .vertical) {
                Text(placeholder)
                    .foregroundStyle(.textTertiary)
            }
            .font(.app(.body))
            .foregroundStyle(.textPrimary)
            .focused($isFocused)
            .submitLabel(minLines != nil ? .return : onNext == nil ? .done : .next)
            .onSubmit { onNext?() }
            .lineLimit((minLines ?? 1)...)

            if minLines == nil, isFocused, !text.input.isEmpty {
                ClearButton(text: $text.input)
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

/// 입력칸 안에서 쓴 글자를 모두 지우는 버튼
struct ClearButton: View {
    @Binding var text: String

    var body: some View {
        Button("지우기", systemImage: "xmark.circle.fill") { text = "" }
            .labelStyle(.iconOnly)
            .buttonStyle(.plain)
            .foregroundStyle(.textDisabled)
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
