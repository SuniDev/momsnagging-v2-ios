import Domain
import SwiftUI

/// 온보딩과 호칭 설정. 끝내기 전에 앱을 끄면 처음부터 다시 보여준다.
struct StartView: View {
    let onFinish: (Nickname) -> Void

    @State private var isSettingNickname = false

    var body: some View {
        NavigationStack {
            OnboardingView {
                isSettingNickname = true
            }
            .navigationDestination(isPresented: $isSettingNickname) {
                NicknameView(onFinish: onFinish)
            }
        }
    }
}
