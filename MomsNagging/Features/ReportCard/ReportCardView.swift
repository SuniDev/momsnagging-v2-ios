import Domain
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

    @Environment(AppNavigation.self) private var navigation
    @State private var page = Page.calendar
    @State private var isAwardsPresented = false
    /// 달력에서 고른 날짜와 통계에서 보던 달. 달력과 통계를 오가도 그대로 둔다. 처음에는 오늘과 이번 달을 본다.
    @State private var pickedDay: CalendarDay?
    @State private var pickedMonth: Month?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ChoiceBar(choices: Page.allCases, selection: $page, title: \.title)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                switch page {
                case .calendar: ReportCalendarView(pickedDay: $pickedDay)
                case .statistics: StatisticsView(pickedMonth: $pickedMonth)
                }
            }
            .background(.surface)
            .screenTitle("성적표")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("상장", image: .iconMedal) { isAwardsPresented = true }
                        .tint(.textPrimary)
                }
            }
            .sheet(isPresented: $isAwardsPresented) { AwardsView() }
            // 창을 연 채 알림을 누르면 홈을 가린다. (R14)
            .onChange(of: navigation.tab) { isAwardsPresented = false }
        }
    }
}
