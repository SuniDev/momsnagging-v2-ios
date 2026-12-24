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

    var icon: ImageResource {
        switch self {
        case .home: .iconHome
        case .reportCard: .iconReportCard
        case .my: .iconMy
        }
    }
}
