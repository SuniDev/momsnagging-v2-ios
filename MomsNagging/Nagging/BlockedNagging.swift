import Domain
import SwiftUI
import UIKit

/// 일정에 알림을 켜 뒀는데도 울리지 않는 까닭 (R13)
enum BlockedNagging: Equatable {
    /// 기기 설정에서 알림을 막아 뒀다.
    case byDevice
    /// 앱의 알림 설정에서 할일 알림이나 습관 알림을 꺼 뒀다.
    case bySettings

    /// 알림을 켜지 않았거나, 막힌 것이 없으면 `nil`이다.
    init?(_ form: ScheduleForm, settings: NaggingSettings, isDenied: Bool) {
        guard form.reminder != nil else { return nil }
        if isDenied {
            self = .byDevice
        } else if !(form.isHabit ? settings.habits : settings.todos) {
            self = .bySettings
        } else {
            return nil
        }
    }
}

/// 잔소리가 울리지 않는 까닭을 알려주고, 그 자리에서 풀게 하는 칸
struct BlockedNaggingNotice: View {
    let message: LocalizedStringResource
    let actionTitle: LocalizedStringResource
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(message)
                .font(.app(.body))
                .foregroundStyle(.textPrimary)
            Button(action: action) {
                Text(actionTitle)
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
}

/// 기기 설정에서 알림을 막아 뒀을 때 보여주는 칸. 설정 앱으로 보낸다.
struct DeniedNaggingNotice: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        BlockedNaggingNotice(
            message: "기기 설정에서 알림을 막아 둬서 엄마가 잔소리를 못 한단다.", actionTitle: "설정에서 알림 켜기"
        ) {
            if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
        }
    }
}
