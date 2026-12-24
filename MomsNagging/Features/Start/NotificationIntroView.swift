import Domain
import SwiftUI

/// 알림이 왜 필요한지 알려주고 시스템 권한 창을 띄운다.
struct NotificationIntroView: View {
    let onContinue: () async -> Void

    @State private var isAsking = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            SpeechBubble(tail: .bottom) {
                Text("알림을 켜 두면 엄마가 제때 잔소리해 줄 수 있단다.")
            }
            FaceView(face: .mom(.warm), size: 96)
            Spacer()
            Button {
                isAsking = true
                Task {
                    await onContinue()
                    isAsking = false
                }
            } label: {
                Text("알겠어요")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.primary)
            .disabled(isAsking)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(.surface)
    }
}

#Preview {
    NotificationIntroView {}
}
