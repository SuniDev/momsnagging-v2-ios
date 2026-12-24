import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ComingSoonView(stage: 4)
                .screenTitle("홈")
        }
    }
}
