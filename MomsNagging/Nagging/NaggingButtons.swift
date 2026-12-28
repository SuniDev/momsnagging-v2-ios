import Domain
import Foundation
import UserNotifications

// 일정 알림의 버튼 (R17)

extension UNNotificationCategory {
    /// 버튼 묶음은 앱을 켤 때 모두 등록해 두고, 알림에는 그 이름만 적는다.
    static let naggings: Set<UNNotificationCategory> = {
        let buttons: [[ScheduleAction]] = [[.complete], [.complete, .postpone], [.complete, .skip]]
        return Set(buttons.map { UNNotificationCategory(actions: $0) })
    }()

    /// 할 수 있는 동작이 없으면 빈 이름이고, 버튼도 나오지 않는다.
    static func identifier(for actions: [ScheduleAction]) -> String {
        actions.map(\.rawValue).joined(separator: "-")
    }

    private convenience init(actions: [ScheduleAction]) {
        self.init(
            identifier: Self.identifier(for: actions),
            // 옵션을 주지 않으면 앱을 화면에 띄우지 않고, 기기가 잠겨 있어도 누를 수 있다.
            actions: actions.map {
                UNNotificationAction(identifier: $0.rawValue, title: String(localized: $0.title), options: [])
            },
            intentIdentifiers: []
        )
    }
}

private extension ScheduleAction {
    var title: LocalizedStringResource {
        switch self {
        case .complete: "완료"
        case .postpone: "미룸"
        case .skip: "건너뜀"
        }
    }
}

extension UNNotificationRequest {
    /// 버튼을 눌렀는데 하지 못했을 때, 그 자리에서 바로 까닭을 말해 주는 알림
    convenience init(refusing original: UNNotificationRequest, because error: any Error) {
        let content = UNMutableNotificationContent()
        content.title = original.content.title
        content.userInfo = original.content.userInfo
        if let refusal = error as? ScheduleActionRefusal {
            content.body = String(localized: refusal.message)
        } else {
            content.body = String(localized: "저장하지 못했단다. 잠시 뒤에 다시 해 보렴.")
            // 다시 누를 수 있게 같은 버튼을 넣는다.
            content.categoryIdentifier = original.content.categoryIdentifier
        }
        // 그 일정에 새로 예약한 알림이 있어도 바꾸지 않게 다른 id를 쓴다.
        self.init(identifier: UUID().uuidString, content: content, trigger: nil)
    }
}

private extension ScheduleActionRefusal {
    var message: LocalizedStringResource {
        switch self {
        case .notFound: "지웠거나 날짜를 바꾼 일정이란다."
        case .alreadyCompleted: "이미 완료한 일정이란다. 먼저 체크를 풀어 주렴."
        case .alreadyPostponed: "이미 미룬 할일이란다. 먼저 미룸을 취소해 주렴."
        case .alreadySkipped: "이미 건너뛴 습관이란다. 먼저 건너뜀을 취소해 주렴."
        case .noSkipsLeft: "해당 습관은 더 이상 건너뛸 수 없단다!"
        }
    }
}
