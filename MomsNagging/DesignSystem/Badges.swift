import Domain
import SwiftUI

/// 상장 그림. v1 그림을 넣을 때까지 기호를 임시로 쓴다.
struct AwardBadge: View {
    let award: Award
    let size: CGFloat

    var body: some View {
        Image(systemName: symbol)
            .resizable()
            .scaledToFit()
            .foregroundStyle(.brand)
            .padding(size / 4)
            .frame(width: size, height: size)
            .background(.brandSoft, in: .circle)
            .accessibilityHidden(true)
    }

    private var symbol: String {
        switch award {
        case .neighborhood: "house"
        case .nation: "flag"
        case .earth: "globe.asia.australia"
        case .universe: "sparkles"
        }
    }
}

/// 등급 그림. v1 그림을 넣을 때까지 글자를 임시로 쓴다.
struct GradeBadge: View {
    let grade: WeeklyGrade
    let size: CGFloat

    var body: some View {
        Text(grade.name)
            .font(.custom(AppFont.Weight.bold.rawValue, fixedSize: size / 2))
            .foregroundStyle(.textPrimary)
            .frame(width: size, height: size)
            .background(.highlight, in: .circle)
    }
}
