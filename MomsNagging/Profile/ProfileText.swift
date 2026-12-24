import Domain
import Foundation

// 호칭과 엄마 성격을 보여줄 때 쓰는 문구

extension Nickname {
    var text: String {
        switch self {
        case .son: String(localized: "아들")
        case .daughter: String(localized: "딸")
        case .custom(let custom): custom.text
        }
    }
}

extension MomPersonality {
    var name: LocalizedStringResource {
        switch self {
        case .warm: "다정한 엄마"
        case .cool: "냉정한 엄마"
        case .angry: "화가 많은 엄마"
        }
    }

    var summary: LocalizedStringResource {
        switch self {
        case .warm: "칭찬과 격려를 아끼지 않는 엄마"
        case .cool: "꼭 필요한 말만 짧게 하는 엄마"
        case .angry: "답답해서 자꾸 목소리가 커지는 엄마"
        }
    }

    /// 말투 예시. 앞에 호칭을 붙여 보여준다.
    func example(for nickname: String) -> LocalizedStringResource {
        switch self {
        case .warm: "\(nickname), 오늘 밥은 잘 챙겨 먹었어~?"
        case .cool: "\(nickname), 밥은 먹었니."
        case .angry: "\(nickname), 엄마가 밥 먹으라고 했어 안 했어!!!"
        }
    }
}
