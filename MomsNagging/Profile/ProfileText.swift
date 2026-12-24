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

    /// 일정을 완료했을 때 하는 말
    func praise(for nickname: String) -> LocalizedStringResource {
        switch self {
        case .warm: "우리 \(nickname), 정말 잘했어~!"
        case .cool: "했구나. 수고했다."
        case .angry: "이렇게 잘하면서 왜 미뤘어!!!"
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
    /// 지난주 성적을 보고 하는 말
    func comment(on grade: WeeklyGrade, for nickname: String) -> LocalizedStringResource {
        switch self {
        case .warm:
            switch grade {
            case .su: "우리 \(nickname), 100점 만점에 100점~!"
            case .woo: "내 새끼~ 너무 잘했어! 엄마가 항상 응원해!"
            case .mi: "노력하는 사람이 제일 멋진 거 알지~? 엄마가 사랑해!"
            case .yang, .ga: "엄마는 우리 \(nickname) 건강하기만 하면 돼~ 고생했어, 이번 주도 파이팅!"
            }
        case .cool:
            switch grade {
            case .su: "잘했네. 지금처럼만 해."
            case .woo: "그래. 잘 봤다."
            case .mi: "조금 아쉽긴 하지만, 수고 많았어."
            case .yang, .ga: "이번 주 용돈은 없다."
            }
        case .angry:
            switch grade {
            case .su: "이번엔 좀 잘했네!! 이렇게 잘할 줄 알면서 여태 왜 그랬던 거야!!"
            case .woo: "엄마가 항상 말했지!! 너는 꼭 몇 개씩 빼놓더라!!"
            case .mi: "이거 보고 느낀 점 없니!!"
            case .yang, .ga: "도대체 왜 그러니!! 나중에 커서 뭐가 되려고 그래!!"
            }
        }
    }

    /// 일기 내용 칸에 미리 보여주는 말
    var diaryQuestion: LocalizedStringResource {
        switch self {
        case .warm: "오늘 하루 어땠어~?"
        case .cool: "오늘 어땠니."
        case .angry: "너는 꼭 엄마가 먼저 물어봐야 대답하더라!! 오늘 어떻게 보냈어!!"
        }
    }

    /// 일기를 저장했을 때 하는 말
    func diaryThanks(for nickname: String) -> LocalizedStringResource {
        switch self {
        case .warm: "우리 \(nickname), 오늘 하루도 수고 많았어~!"
        case .cool: "그래. 수고했다."
        case .angry: "다 썼다고 놀지 말고 내일 할 거 미리 준비해 놔!!"
        }
    }
}

extension UserProfile {
    /// 각오를 쓰지 않았을 때 대신 보여주는 말
    static let defaultResolution: LocalizedStringResource = "오늘 하루도 파이팅 🔥"
}
