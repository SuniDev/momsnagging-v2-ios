import Domain
import SwiftUI

/// 상장 그림. 아직 못 받은 상장은 흐린 그림으로 보여준다. (R11)
///
/// 그림 속 동그라미에 호칭에 맞는 상장 이름을 써넣는다.
struct AwardBadge: View {
    let award: Award
    let nickname: Nickname
    var isEarned = true
    let size: CGFloat

    /// 이름을 쓰는 동그라미의 지름
    private var labelSize: CGFloat { size * 0.43 }

    var body: some View {
        Image(isEarned ? earnedImage : lockedImage)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .overlay(alignment: .bottomTrailing) {
                Text(verbatim: String(localized: award.name(for: nickname)).replacing(" ", with: "\n"))
                    .font(.custom(AppFont.Weight.semiBold.rawValue, fixedSize: size * 0.085))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.surface.opacity(isEarned ? 1 : 0.9))
                    .frame(width: labelSize, height: labelSize)
            }
            .accessibilityHidden(true)
    }

    private var earnedImage: ImageResource {
        switch award {
        case .neighborhood: .awardNeighborhood
        case .nation: .awardNation
        case .earth: .awardEarth
        case .universe: .awardUniverse
        }
    }

    private var lockedImage: ImageResource {
        switch award {
        case .neighborhood: .awardNeighborhoodLocked
        case .nation: .awardNationLocked
        case .earth: .awardEarthLocked
        case .universe: .awardUniverseLocked
        }
    }
}

/// 등급 그림. 등급 글자가 그림에 들어 있다. (R10)
struct GradeBadge: View {
    let grade: WeeklyGrade

    var body: some View {
        Image(image)
            .resizable()
            .scaledToFit()
            .frame(height: 150)
            .accessibilityLabel(Text(grade.name))
    }

    private var image: ImageResource {
        switch grade {
        case .su: .grade1
        case .woo: .grade2
        case .mi: .grade3
        case .yang: .grade4
        case .ga: .grade5
        }
    }
}
