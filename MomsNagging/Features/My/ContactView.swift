import SwiftUI

/// 문의하기. 받는 주소와 앱 정보를 채운 메일을 연다.
struct ContactView: View {
    @Environment(\.openURL) private var openURL

    let email: String

    @State private var isMailUnavailable = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(.megaphone)
                    .accessibilityHidden(true)
                Text("엄마의 잔소리에게\n하고 싶은 말을 전해 주렴.")
                    .font(.app(.heading))
                    .foregroundStyle(.textPrimary)
                Text("작은 의견도 귀담아듣고 더 나은 엄마의 잔소리가 될게.")
                    .font(.app(.body))
                    .foregroundStyle(.textSecondary)
                Button(action: writeMail) {
                    Text("메일 쓰기")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primary)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
            .padding(.vertical, 40)
        }
        .background(.surface)
        .screenTitle("문의하기")
        .toolbarVisibility(.hidden, for: .tabBar)
        .alert("메일 앱을 열지 못했단다.", isPresented: $isMailUnavailable) {
            Button("주소 복사") { UIPasteboard.general.string = email }
            Button("닫기", role: .cancel) {}
        } message: {
            Text("\(email)로 보내 주렴.")
        }
    }

    private func writeMail() {
        guard let url = AppInfo.contactURL(to: email) else { return }
        openURL(url) { isOpened in
            if !isOpened { isMailUnavailable = true }
        }
    }
}
