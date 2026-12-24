import Domain
import SwiftUI

struct NicknameView: View {
    let onFinish: (Nickname) -> Void

    @State private var form: NicknameForm
    @FocusState private var isTyping: Bool
    private let current: Nickname?

    /// - Parameter current: 지금 호칭. 처음 정할 때는 `nil`이다.
    init(current: Nickname? = nil, onFinish: @escaping (Nickname) -> Void) {
        self.current = current
        self.onFinish = onFinish
        _form = State(initialValue: NicknameForm(current))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                HStack(spacing: 8) {
                    FaceView(face: .expression(.smiling))
                    SpeechBubble {
                        Text("엄마가 널 뭐라고 부를까?")
                    }
                    Spacer(minLength: 0)
                }

                VStack(spacing: 16) {
                    HStack(spacing: 12) {
                        ForEach(NicknameForm.Choice.allCases, id: \.self, content: choiceButton)
                    }
                    if form.choice == .other {
                        customField
                    }
                }
                .padding(20)
                .background(.surfaceMuted, in: .rect(cornerRadius: 20))
            }
            .padding(24)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            // 키보드가 올라와도 미리보기가 보이게 버튼과 함께 아래에 붙여 둔다.
            VStack(spacing: 12) {
                preview
                Button {
                    if let nickname = form.nickname { onFinish(nickname) }
                } label: {
                    Text("네 엄마!")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primary)
                .disabled(form.nickname == nil || form.nickname == current)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(.surface)
        }
        .background(.surface)
        .screenTitle("호칭 설정")
    }

    private func choiceButton(_ choice: NicknameForm.Choice) -> some View {
        let isSelected = form.choice == choice
        return Button {
            form.choice = choice
            isTyping = choice == .other
        } label: {
            VStack(spacing: 10) {
                FaceView(face: choice.face, size: 48)
                    .opacity(isSelected ? 1 : 0.5)
                Text(choice.title)
                    .font(.app(isSelected ? .bodyStrong : .body))
                    .foregroundStyle(isSelected ? .textPrimary : .textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(.surface, in: .rect(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? .brand : .outline, lineWidth: isSelected ? 2 : 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// 작은 화면에서는 키보드가 올라오면 입력칸 아래가 가려져서, 안내를 입력칸 위에 둔다.
    private var customField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Group {
                if form.nickname != nil {
                    Text("그거 참 좋은 호칭이구나!")
                        .foregroundStyle(.positive)
                } else {
                    Text("한글, 영어, 숫자로 10자까지 쓸 수 있단다.")
                        .foregroundStyle(form.isCustomTextInvalid ? .danger : .textSecondary)
                }
            }
            .font(.app(.label))

            HStack(spacing: 8) {
                TextField("엄마가 부를 호칭", text: $form.customText)
                    .font(.app(.body))
                    .foregroundStyle(.textPrimary)
                    .focused($isTyping)
                    .submitLabel(.done)
                    .autocorrectionDisabled()
                if isTyping, !form.customText.isEmpty {
                    ClearButton(text: $form.customText)
                }
            }
            .padding(12)
            .background(.surface, in: .rect(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(form.isCustomTextInvalid ? .danger : .outline)
            }
        }
    }

    private var preview: some View {
        let nickname = form.nickname?.text ?? "○○"
        return VStack(spacing: 4) {
            Text("우리 \(Text(verbatim: nickname).foregroundStyle(.brand))")
                .font(.app(.title))
                .foregroundStyle(.textPrimary)
            if current == nil {
                Text("호칭은 나중에 ‘마이’에서 바꿀 수 있단다.")
                    .font(.app(.label))
                    .foregroundStyle(.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
    }
}

/// 호칭 설정에서 고르고 쓴 값
struct NicknameForm {
    enum Choice: CaseIterable {
        case son, daughter, other

        var title: LocalizedStringResource {
            switch self {
            case .son: "아들"
            case .daughter: "딸"
            case .other: "기타"
            }
        }

        var face: Face {
            switch self {
            case .son: .son
            case .daughter: .daughter
            case .other: .other
            }
        }
    }

    var choice: Choice?
    var customText = ""

    /// 맞게 고르거나 썼을 때만 있다.
    var nickname: Nickname? {
        switch choice {
        case .son: .son
        case .daughter: .daughter
        case .other: Nickname(custom: customText)
        case nil: nil
        }
    }

    /// 아직 쓰지 않았으면 틀린 것으로 보지 않는다.
    var isCustomTextInvalid: Bool {
        choice == .other && !customText.isEmpty && nickname == nil
    }
}

#Preview {
    NavigationStack {
        NicknameView { _ in }
    }
}

extension NicknameForm {
    /// 이미 쓰는 호칭에서 시작한다.
    init(_ nickname: Nickname?) {
        switch nickname {
        case .son: self.init(choice: .son)
        case .daughter: self.init(choice: .daughter)
        case .custom(let custom): self.init(choice: .other, customText: custom.text)
        case nil: self.init()
        }
    }
}
