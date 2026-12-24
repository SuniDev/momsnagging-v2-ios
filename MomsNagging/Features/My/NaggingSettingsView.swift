import Domain
import SwiftUI
import UIKit

/// 잔소리 알림을 종류마다 켜고 끈다. (R13)
struct NaggingSettingsView: View {
    @Environment(ProfileStore.self) private var profileStore
    @Environment(\.notificationPermission) private var notificationPermission
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL

    /// 기기 설정에서 알림을 막아 뒀는지
    @State private var isDenied = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if isDenied { deniedNotice }

                VStack(spacing: 0) {
                    row("전체 알림", \.isAllOn, isStrong: true)
                    Divider()
                    row("할일 알림", \.todos)
                    row("습관 알림", \.habits)
                    row("주간 평가 알림", \.weeklyReport, detail: "월요일 아침 9시에 지난주 성적을 알려 준단다.")
                    row("기타 알림", \.others, detail: "엄마가 생각날 때마다 하는 잔소리란다.")
                }
                .disabled(isDenied)
                .opacity(isDenied ? 0.4 : 1)
            }
            .padding(24)
        }
        .background(.surface)
        .screenTitle("알림 설정")
        .toolbarVisibility(.hidden, for: .tabBar)
        // 설정 앱에서 바꾸고 돌아왔을 때도 다시 본다.
        .task(id: scenePhase) { isDenied = await notificationPermission.isDenied() }
    }

    private var deniedNotice: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("기기 설정에서 알림을 막아 둬서 엄마가 잔소리를 못 한단다.")
                .font(.app(.body))
                .foregroundStyle(.textPrimary)
            Button {
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
            } label: {
                Text("설정에서 알림 켜기")
                    .font(.app(.bodyStrong))
                    .foregroundStyle(.brand)
                    .frame(minHeight: 44)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.highlightSoft, in: .rect(cornerRadius: 12))
    }

    private func row(
        _ title: LocalizedStringResource, _ setting: WritableKeyPath<NaggingSettings, Bool>,
        detail: LocalizedStringResource? = nil, isStrong: Bool = false
    ) -> some View {
        Toggle(isOn: binding(setting)) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.app(isStrong ? .bodyStrong : .body))
                    .foregroundStyle(.textPrimary)
                if let detail {
                    Text(detail)
                        .font(.app(.label))
                        .foregroundStyle(.textSecondary)
                }
            }
        }
        .tint(.brand)
        .padding(.vertical, 14)
    }

    private func binding(_ setting: WritableKeyPath<NaggingSettings, Bool>) -> Binding<Bool> {
        Binding {
            profileStore.profile?.naggingSettings[keyPath: setting] ?? false
        } set: { isOn in
            profileStore.update { $0.naggingSettings[keyPath: setting] = isOn }
        }
    }
}
