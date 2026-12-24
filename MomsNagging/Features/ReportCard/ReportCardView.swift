import SwiftUI

struct ReportCardView: View {
    var body: some View {
        NavigationStack {
            ComingSoonView(stage: 7)
                .screenTitle("성적표")
        }
    }
}
