import SwiftUI

struct RootView: View {
    @State private var selection = AppTab.home

    var body: some View {
        TabView(selection: $selection) {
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
        .tint(.brand)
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

#Preview {
    RootView()
}
