import SwiftUI

enum AppTab: CaseIterable, Identifiable {
    case home
    case reportCard
    case my

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .home: "홈"
        case .reportCard: "성적표"
        case .my: "마이"
        }
    }

    var symbol: String {
        switch self {
        case .home: "house"
        case .reportCard: "list.clipboard"
        case .my: "person"
        }
    }
}
