import Foundation

/// 기록이 아니라 화면이 기억해 두는 값. `@AppStorage`의 이름으로 쓴다.
enum AppSetting: String, CaseIterable {
    case hidesReorderGuide
    case guideStep
    case hasAskedForReview

    static func eraseAll() {
        allCases.forEach { UserDefaults.standard.removeObject(forKey: $0.rawValue) }
    }
}
