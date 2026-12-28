import Domain
import Foundation

// 등급과 상장을 보여줄 때 쓰는 문구

extension WeeklyGrade {
    var name: LocalizedStringResource {
        switch self {
        case .su: "수"
        case .woo: "우"
        case .mi: "미"
        case .yang: "양"
        case .ga: "가"
        }
    }
}

extension Award {
    /// 호칭을 딸로 고른 사람에게는 엄친딸로 보여준다. (R11)
    func name(for nickname: Nickname) -> LocalizedStringResource {
        let isDaughter = nickname == .daughter
        return switch self {
        case .neighborhood: isDaughter ? "우리동네 엄친딸" : "우리동네 엄친아"
        case .nation: isDaughter ? "우리나라 엄친딸" : "우리나라 엄친아"
        case .earth: isDaughter ? "지구 엄친딸" : "지구 엄친아"
        case .universe: isDaughter ? "우주 엄친딸" : "우주 엄친아"
        }
    }
}

extension MomExpression {
    var name: LocalizedStringResource {
        switch self {
        case .smiling: "전체 수행\n100%"
        case .neutral: "일부 수행\n1~99%"
        case .angry: "미수행\n0%"
        case .unknown: "일정\n없음"
        case .undecided: "아직\n안 함"
        }
    }
}
