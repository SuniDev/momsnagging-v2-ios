import SwiftUI

/// 나란히 놓인 몇 가지 중에 하나를 고르는 막대
struct ChoiceBar<Choice: Hashable>: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    let choices: [Choice]
    @Binding var selection: Choice
    let title: (Choice) -> LocalizedStringResource

    var body: some View {
        // 글자가 아주 크면 한 줄에 들어가지 않아 위아래로 쌓는다.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        layout {
            ForEach(choices, id: \.self, content: button)
        }
        .padding(4)
        .overlay { RoundedRectangle(cornerRadius: 10).stroke(.outline) }
    }

    private func button(_ choice: Choice) -> some View {
        let isSelected = selection == choice
        return Button {
            selection = choice
        } label: {
            Text(title(choice))
                .font(.app(isSelected ? .labelStrong : .label))
                .foregroundStyle(isSelected ? .textPrimary : .textSecondary)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(isSelected ? .brandSoft : .clear, in: .rect(cornerRadius: 8))
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
