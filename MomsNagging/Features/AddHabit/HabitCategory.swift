import Foundation

/// 추천 습관의 분류. 분류마다 열 개씩 있다.
enum HabitCategory: CaseIterable {
    case living, exercise, growth, productivity, eating, other

    var name: LocalizedStringResource {
        switch self {
        case .living: "생활"
        case .exercise: "운동"
        case .growth: "성장"
        case .productivity: "생산성"
        case .eating: "식습관"
        case .other: "기타"
        }
    }

    var symbol: String {
        switch self {
        case .living: "sofa"
        case .exercise: "figure.run"
        case .growth: "book"
        case .productivity: "stopwatch"
        case .eating: "carrot"
        case .other: "bubbles.and.sparkles"
        }
    }
}
