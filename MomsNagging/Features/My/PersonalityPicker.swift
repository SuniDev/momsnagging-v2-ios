import Domain
import SwiftUI

/// 엄마 성격 고르기. 고르면 바로 저장되고 설명과 예시가 바뀐다.
struct PersonalityPicker: View {
    let selection: MomPersonality
    let nickname: Nickname
    let onSelect: (MomPersonality) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("엄마 성격")
                .font(.app(.bodyStrong))
                .foregroundStyle(.textPrimary)
                .accessibilityAddTraits(.isHeader)

            HStack(alignment: .top, spacing: 12) {
                ForEach(MomPersonality.allCases, id: \.self, content: option)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(selection.summary)
                    .font(.app(.labelStrong))
                    .foregroundStyle(.textPrimary)
                Text(selection.example(for: nickname.text))
                    .font(.app(.label))
                    .foregroundStyle(.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(.surfaceMuted, in: .rect(cornerRadius: 12))
            .accessibilityElement(children: .combine)
        }
    }

    private func option(_ personality: MomPersonality) -> some View {
        let isSelected = personality == selection
        return Button {
            onSelect(personality)
        } label: {
            VStack(spacing: 10) {
                FaceView(face: .mom(personality), size: 60)
                    .opacity(isSelected ? 1 : 0.5)
                Text(personality.name)
                    .font(.app(isSelected ? .labelStrong : .label))
                    .foregroundStyle(isSelected ? .textPrimary : .textSecondary)
                    .multilineTextAlignment(.center)
                Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                    .foregroundStyle(isSelected ? .brand : .textDisabled)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
