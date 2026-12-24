import Domain
import SwiftUI

/// 상장 4개. 아직 못 받은 것은 흐리게 보여준다. (R11)
struct AwardsView: View {
    @Environment(GradeStore.self) private var gradeStore
    @Environment(ProfileStore.self) private var profileStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let nickname = profileStore.profile?.nickname ?? .son
        let columns = dynamicTypeSize.isAccessibilitySize ? 1 : 2

        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    LazyVGrid(columns: Array(repeating: GridItem(spacing: 16), count: columns), spacing: 32) {
                        ForEach(Award.allCases, id: \.self) { award in
                            badge(award, nickname, isEarned: gradeStore.book.awards.contains(award))
                        }
                    }
                    Text("월요일마다 받는 주간 평가에서 ‘수’를 모으면 상장을 받을 수 있단다.")
                        .font(.app(.body))
                        .foregroundStyle(.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(24)
            }
            .background(.surface)
            .screenTitle("상장")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("닫기", systemImage: "xmark") { dismiss() }
                        .tint(.textPrimary)
                }
            }
        }
    }

    private func badge(_ award: Award, _ nickname: Nickname, isEarned: Bool) -> some View {
        VStack(spacing: 8) {
            AwardBadge(award: award, nickname: nickname, isEarned: isEarned, size: 132)
            // 이름은 그림에도 있어서, 글자를 아주 크게 볼 때만 아래에 한 번 더 쓴다.
            if dynamicTypeSize.isAccessibilitySize {
                Text(award.name(for: nickname))
                    .font(.app(.bodyStrong))
                    .foregroundStyle(isEarned ? .textPrimary : .textSecondary)
            }
            Text("수 \(award.requiredGradeCount)개")
                .font(.app(.label))
                .foregroundStyle(.textSecondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(Text(award.name(for: nickname))), 수 \(award.requiredGradeCount)개"))
        .accessibilityValue(isEarned ? "받음" : "아직 못 받음")
    }
}
