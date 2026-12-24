import SwiftUI

struct ReportCardView: View {
    private enum Page: CaseIterable {
        case calendar
        case statistics

        var title: LocalizedStringResource {
            switch self {
            case .calendar: "달력"
            case .statistics: "통계"
            }
        }
    }

    @State private var page = Page.calendar
    @Environment(AppNavigation.self) private var navigation
    @State private var isAwardsPresented = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ChoiceBar(choices: Page.allCases, selection: $page, title: \.title)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                switch page {
                case .calendar: ReportCalendarView()
                case .statistics: StatisticsView()
                }
            }
            .background(.surface)
            .screenTitle("성적표")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("상장", systemImage: "medal") { isAwardsPresented = true }
                        .tint(.textPrimary)
                }
            }
            .sheet(isPresented: $isAwardsPresented) { AwardsView() }
        }
    }
}
            // 창을 연 채 알림을 누르면 홈을 가린다. (R14)
            .onChange(of: navigation.tab) { isAwardsPresented = false }
