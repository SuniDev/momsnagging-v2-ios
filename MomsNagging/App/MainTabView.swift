import SwiftUI

struct MainTabView: View {
    @Environment(AppNavigation.self) private var navigation
    @Environment(GradeStore.self) private var gradeStore
    @Environment(ProfileStore.self) private var profileStore

    var body: some View {
        @Bindable var navigation = navigation

        TabView(selection: $navigation.tab) {
            ForEach(AppTab.allCases) { tab in
                Tab(value: tab) {
                    screen(for: tab)
                } label: {
                    Label {
                        Text(tab.title)
                    } icon: {
                        Image(systemName: tab.symbol)
                    }
                }
            }
        }
        // 탭 막대까지 덮어야 해서 홈이 아니라 여기에 붙인다.
        .overlay {
            if navigation.tab == .home, let news = gradeStore.news.first, let profile = profileStore.profile {
                GradeNewsView(news: news, profile: profile, onClose: gradeStore.dismissNews)
                    .transition(.opacity)
            }
        }
        .animation(.snappy, value: gradeStore.news)
    }

    @ViewBuilder
    private func screen(for tab: AppTab) -> some View {
        switch tab {
        case .home: HomeView()
        case .reportCard: ReportCardView()
        case .my: MyView()
        }
    }
}
