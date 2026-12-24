import Domain
import SwiftUI

/// 습관을 직접 만들지, 추천 습관에서 고를지 정한다.
struct AddHabitView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title3) private var symbolSize: CGFloat = 32

    /// 홈에서 보고 있던 날짜. 새 습관의 시작 날짜가 된다.
    let day: CalendarDay

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 40) {
                section("직접 입력") {
                    NavigationLink(value: HomeRoute.form(.newHabit(on: day))) {
                        Label("나만의 습관 만들기", systemImage: "plus")
                            .font(.app(.heading))
                            .foregroundStyle(.brand)
                            .padding(18)
                            .frame(maxWidth: .infinity)
                            .overlay { RoundedRectangle(cornerRadius: 12).stroke(.brand) }
                            .contentShape(.rect)
                    }
                }

                section("추천 습관") {
                    let columns = dynamicTypeSize.isAccessibilitySize ? 1 : 2
                    LazyVGrid(columns: Array(repeating: GridItem(spacing: 16), count: columns), spacing: 16) {
                        ForEach(HabitCategory.allCases, id: \.self) { category in
                            NavigationLink(value: HomeRoute.recommendedHabits(category, on: day)) {
                                card(category)
                            }
                        }
                    }
                }
            }
            .buttonStyle(.plain)
            .padding(24)
        }
        .background(.surface)
        .screenTitle("습관 추가")
        .toolbarVisibility(.hidden, for: .tabBar)
    }

    private func section(
        _ title: LocalizedStringResource, @ViewBuilder content: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.app(.bodyStrong))
                .foregroundStyle(.textPrimary)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }

    private func card(_ category: HabitCategory) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(category.name)
                .font(.app(.bodyStrong))
                .foregroundStyle(.textPrimary)
            Image(systemName: category.symbol)
                .resizable()
                .scaledToFit()
                .foregroundStyle(.brandMedium)
                .frame(width: symbolSize, height: symbolSize)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .accessibilityHidden(true)
        }
        .padding(16)
        .background(.highlightSoft, in: .rect(cornerRadius: 12))
        .contentShape(.rect)
    }
}

/// 한 분류의 추천 습관 목록
struct RecommendedHabitsView: View {
    let category: HabitCategory
    let day: CalendarDay

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(category.habits.map { String(localized: $0) }, id: \.self) { habit in
                    NavigationLink(value: HomeRoute.form(.newHabit(on: day, title: habit))) {
                        HStack(spacing: 12) {
                            Text(verbatim: habit)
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
                    Divider()
                }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24)
        }
        .background(.surface)
        .screenTitle(category.name)
        .toolbarVisibility(.hidden, for: .tabBar)
    }
}

#Preview {
    NavigationStack {
        AddHabitView(day: TodayClock().today)
    }
}
