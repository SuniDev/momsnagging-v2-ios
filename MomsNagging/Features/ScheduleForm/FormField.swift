import SwiftUI

/// 상세 화면의 한 항목. 위에 이름이, 아래에 고르거나 쓰는 칸이 있다.
struct FormField<Accessory: View, Content: View>: View {
    private let title: LocalizedStringResource
    private let isRequired: Bool
    private let accessory: Accessory
    private let content: Content

    init(
        _ title: LocalizedStringResource,
        isRequired: Bool,
        @ViewBuilder accessory: () -> Accessory = { EmptyView() },
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.isRequired = isRequired
        self.accessory = accessory()
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.app(.bodyStrong))
                    .foregroundStyle(.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                if isRequired {
                    Text(verbatim: "*")
                        .font(.app(.bodyStrong))
                        .foregroundStyle(.brand)
                        .accessibilityLabel("필수")
                }
                Spacer(minLength: 0)
                accessory
            }
            content
        }
    }
}

/// 눌러서 다른 곳에서 고르는 칸. 아직 고르지 않았으면 안내 문구를 보여준다.
struct ChoiceField: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// VoiceOver가 읽는 항목 이름
    let title: LocalizedStringResource
    let value: String?
    /// VoiceOver가 읽는 값. 비우면 `value`를 읽는다.
    var spokenValue: String?
    var placeholder: LocalizedStringResource?
    /// `nil`이면 바꿀 수 없다.
    let action: (() -> Void)?

    var body: some View {
        Button {
            action?()
        } label: {
            // 글자가 아주 크면 `수정` 옆에서 날짜가 숫자 가운데서 끊긴다.
            let isStacked = dynamicTypeSize.isAccessibilitySize && value != nil
            let layout = isStacked
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
            layout {
                if let value {
                    Text(verbatim: value)
                        .foregroundStyle(action == nil ? .textSecondary : .textPrimary)
                } else if let placeholder {
                    Text(placeholder)
                        .foregroundStyle(.textTertiary)
                }
                if !isStacked { Spacer(minLength: 0) }
                if value == nil {
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.textPrimary)
                } else if action != nil {
                    Text("수정")
                        .foregroundStyle(.brand)
                }
            }
            .font(.app(.body))
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .frame(minHeight: 52)
            .background(value == nil ? .surface : .surfaceMuted, in: .rect(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(value == nil ? .outline : .clear)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.steady)
        .disabled(action == nil)
        .accessibilityLabel(Text(title))
        .accessibilityValue((spokenValue ?? value).map { Text(verbatim: $0) } ?? Text(placeholder ?? ""))
    }
}
