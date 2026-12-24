import Domain
import SwiftUI

/// 목록에 보여줄 수행 시간 문구를 쓰거나 고른다. 알림 시각과는 상관없다.
struct TimingView: View {
    @Environment(\.dismiss) private var dismiss
    @ScaledMetric(relativeTo: .subheadline) private var choiceWidth: CGFloat = 96

    let onSave: (LimitedText) -> Void
    @State private var timing: LimitedText
    @FocusState private var isTyping: Bool

    init(timing: LimitedText, onSave: @escaping (LimitedText) -> Void) {
        self.onSave = onSave
        _timing = State(initialValue: timing)
    }

    static let choices: [LocalizedStringResource] = [
        "아무 때나", "항상", "오후 11:00", "자기 전", "앱 켤 때마다", "눈 뜨자마자", "지하철에서", "침대에서", "퇴근할 때"
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                FormField("수행 시간", isRequired: true) {
                    TextCount(text: timing)
                } content: {
                    LimitedTextField(
                        placeholder: "어떤 시간 혹은 상황에서 할래?", text: $timing, isFocused: $isTyping
                    )
                }

                VStack(alignment: .leading, spacing: 16) {
                    Text("뭘 입력해야 할지 모르겠다면 아래에서 골라보렴~")
                        .font(.app(.label))
                        .foregroundStyle(.textSecondary)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: choiceWidth), spacing: 12)], spacing: 12) {
                        ForEach(Self.choices.map { String(localized: $0) }, id: \.self, content: choiceButton)
                    }
                }
            }
            .padding(24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(.surface)
        .screenTitle("수행 시간 설정")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("저장") {
                    onSave(timing)
                    dismiss()
                }
                .disabled(timing.value == nil)
            }
        }
    }

    private func choiceButton(_ choice: String) -> some View {
        let isSelected = timing.value == choice
        return Button {
            timing.input = choice
        } label: {
            Text(verbatim: choice)
                .font(.app(.label))
                .foregroundStyle(.textPrimary)
                .padding(.horizontal, 8)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(isSelected ? .highlightMedium : .highlightSoft, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    NavigationStack {
        TimingView(timing: ScheduleForm.newTodo(on: TodayClock().today).timing) { _ in }
    }
}
