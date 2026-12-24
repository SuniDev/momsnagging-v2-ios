import SwiftUI

/// 아직 만들지 않은 화면의 자리. 모든 화면이 완성되면 지운다.
struct ComingSoonView: View {
    let stage: Int

    var body: some View {
        Text("\(stage)단계에서 만들 화면이란다.")
            .font(.app(.body))
            .foregroundStyle(.textSecondary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.surface)
    }
}
