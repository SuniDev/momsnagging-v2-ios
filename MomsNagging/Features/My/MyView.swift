import SwiftUI

struct MyView: View {
    var body: some View {
        NavigationStack {
            ComingSoonView(stage: 8)
                .screenTitle("마이")
                #if DEBUG
                .toolbar {
                    NavigationLink("색 · 글꼴") {
                        DesignCatalogView()
                    }
                }
                #endif
        }
    }
}
