import SwiftUI

/// 습관이나 할 일을 추가하는 둥근 버튼
struct AddButton: View {
    @ScaledMetric(relativeTo: .title3) private var size: CGFloat = 56

    let onAddHabit: () -> Void
    let onAddTodo: () -> Void

    var body: some View {
        Menu {
            Button("습관 추가", image: .iconAddHabit, action: onAddHabit)
            Button("할일 추가", image: .iconAddTodo, action: onAddTodo)
        } label: {
            Image(.iconPlus)
                .resizable()
                .scaledToFit()
                .padding(size * 0.23)
                .foregroundStyle(.surface)
                .frame(width: size, height: size)
                .background(.brand, in: .circle)
                .contentShape(.circle)
        }
        .tint(.textPrimary)
        .accessibilityLabel("추가")
    }
}
