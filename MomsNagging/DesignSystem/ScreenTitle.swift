import SwiftUI

extension View {
    /// 화면 위 가운데에 앱 글꼴로 화면 이름을 보여준다.
    func screenTitle(_ title: LocalizedStringResource) -> some View {
        navigationTitle(Text(title))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(title)
                        .font(.app(.heading))
                        .foregroundStyle(.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                }
            }
    }
}
