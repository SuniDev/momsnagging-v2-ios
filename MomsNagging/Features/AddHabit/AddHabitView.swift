import Domain
import SwiftUI

/// 습관을 직접 만들지, 추천 습관에서 고를지 정한다.
struct AddHabitView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @AppStorage(AppSetting.guideStep.rawValue) private var guideStep = GuideStep.adding

    /// 홈에서 보고 있던 날짜. 새 습관의 시작 날짜가 된다.
    let day: CalendarDay

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 40) {
                if guideStep == .adding {
                    GuideBubble(message: "직접 만들어도 되고, 추천 습관에서 골라도 된단다.")
                }
                section("직접 입력") {
                    NavigationLink(value: HomeRoute.form(.newHabit(on: day))) {
                        Label("나만의 습관 만들기", image: .iconPlus)
                            .font(.app(.heading))
                            .foregroundStyle(.brand)
                            .padding(18)
                            .frame(maxWidth: .infinity)
                            .overlay { RoundedRectangle(cornerRadius: 12).stroke(.brand) }
                            .contentShape(.rect)
                    }
                }

                section("추천 습관") {
                    Text("여기서 고르면 그 습관에 딱 맞는 잔소리를 해 준단다.")
                        .font(.app(.label))
                        .foregroundStyle(.textSecondary)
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
        VStack(alignment: .leading, spacing: 4) {
            Text(category.name)
                .font(.app(.bodyStrong))
                .foregroundStyle(.textPrimary)
            Image(category.image)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .accessibilityHidden(true)
        }
        .padding(16)
        .background(category.color, in: .rect(cornerRadius: 12))
        .contentShape(.rect)
    }
}

/// 한 분류의 추천 습관 목록
struct RecommendedHabitsView: View {
    let category: HabitCategory
    let day: CalendarDay

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(category.habits.map(\.name), id: \.key) { habit in
                    NavigationLink(value: HomeRoute.form(.newHabit(on: day, title: String(localized: habit)))) {
                        Text(habit)
                            .font(.app(.bodyStrong))
                            .foregroundStyle(.textPrimary)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(18)
                            .background(category.color, in: .rect(cornerRadius: 12))
                            .contentShape(.rect)
                    }
                }
            }
            .buttonStyle(.plain)
            .padding(24)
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
