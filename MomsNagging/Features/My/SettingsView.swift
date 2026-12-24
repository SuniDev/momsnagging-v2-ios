import SwiftUI
import UIKit

struct SettingsView: View {
    @Environment(AppNavigation.self) private var navigation
    @Environment(\.eraseEverything) private var eraseEverything
    @Environment(\.openURL) private var openURL

    @State private var isAskingToErase = false
    @State private var isEraseFailed = false
    /// 메일 앱을 열지 못했을 때 보여줄 주소
    @State private var emailToCopy: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                NavigationLink {
                    PrivacyPolicyView()
                } label: {
                    MenuRow(title: "개인정보처리방침")
                }
                Divider()
                if let email = AppInfo.contactEmail {
                    Button { write(to: email) } label: { MenuRow(title: "문의하기") }
                    Divider()
                }
                Button { isAskingToErase = true } label: { MenuRow(title: "데이터 초기화") }
                Divider()
                version
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24)
        }
        .background(.surface)
        .screenTitle("설정")
        .toolbarVisibility(.hidden, for: .tabBar)
        .alert("정말 모두 지우겠니?", isPresented: $isAskingToErase) {
        // 묻는 창을 띄운 채 알림을 누르면 홈을 가린다. (R14)
        .onChange(of: navigation.tab) { isAskingToErase = false }
            Button("아니요", role: .cancel) {}
            Button("모두 지우기", role: .destructive, action: erase)
        } message: {
            Text("습관과 할 일, 일기, 성적표, 호칭이 모두 지워지고 처음 화면으로 돌아간단다. 한 번 지우면 되돌릴 수 없단다.")
        }
        .alert("지우지 못했단다. 잠시 뒤에 다시 해 보렴.", isPresented: $isEraseFailed) {
            Button("확인") {}
        }
        .alert(
            "메일 앱을 열지 못했단다.",
            isPresented: Binding { emailToCopy != nil } set: { if !$0 { emailToCopy = nil } },
            presenting: emailToCopy
        ) { email in
            Button("주소 복사") { UIPasteboard.general.string = email }
            Button("닫기", role: .cancel) {}
        } message: { email in
            Text("\(email)로 보내 주렴.")
        }
    }

    private var version: some View {
        HStack {
            Text("앱 버전")
                .foregroundStyle(.textPrimary)
            Spacer()
            Text(verbatim: AppInfo.version)
                .foregroundStyle(.textSecondary)
        }
        .font(.app(.body))
        .padding(.vertical, 18)
        .accessibilityElement(children: .combine)
    }

    private func write(to email: String) {
        guard let url = AppInfo.contactURL(to: email) else { return }
        openURL(url) { isOpened in
            if !isOpened { emailToCopy = email }
        }
    }

    private func erase() {
        do {
            try eraseEverything()
        } catch {
            isEraseFailed = true
        }
    }
}

extension EnvironmentValues {
    /// 모든 기록과 예약한 알림을 지우고 온보딩으로 돌아간다.
    @Entry var eraseEverything: () throws -> Void = {}
}
