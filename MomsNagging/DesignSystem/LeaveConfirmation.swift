import SwiftUI

extension View {
    /// 저장하지 않은 것이 있으면 뒤로 가기 전에 한 번 더 묻는다.
    func confirmsLeaving(when hasChanges: Bool, message: LocalizedStringResource) -> some View {
        modifier(LeaveConfirmation(hasChanges: hasChanges, message: message))
    }
}

private struct LeaveConfirmation: ViewModifier {
    @Environment(\.dismiss) private var dismiss
    @State private var isAsking = false

    let hasChanges: Bool
    let message: LocalizedStringResource

    func body(content: Content) -> some View {
        content
            // 시스템 뒤로 버튼은 누르는 순간 나가 버려서, 물어야 할 때만 우리 버튼으로 바꾼다.
            .navigationBarBackButtonHidden(hasChanges)
            .toolbar {
                if hasChanges {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("뒤로", systemImage: "chevron.backward") { isAsking = true }
                            .tint(.textPrimary)
                    }
                }
            }
            .gesture(LeftEdgeSwipe(isEnabled: hasChanges) { isAsking = true })
            .alert(Text(message), isPresented: $isAsking) {
                Button("아니요", role: .cancel) {}
                Button("네", role: .destructive) { dismiss() }
            }
    }
}

/// 왼쪽 가장자리를 밀어 뒤로 가려는 동작
private struct LeftEdgeSwipe: UIGestureRecognizerRepresentable {
    let isEnabled: Bool
    let action: () -> Void

    func makeUIGestureRecognizer(context: Context) -> UIScreenEdgePanGestureRecognizer {
        let recognizer = UIScreenEdgePanGestureRecognizer()
        recognizer.edges = .left
        recognizer.isEnabled = isEnabled
        return recognizer
    }

    func updateUIGestureRecognizer(_ recognizer: UIScreenEdgePanGestureRecognizer, context: Context) {
        recognizer.isEnabled = isEnabled
    }

    func handleUIGestureRecognizerAction(_ recognizer: UIScreenEdgePanGestureRecognizer, context: Context) {
        if recognizer.state == .began { action() }
    }
}
