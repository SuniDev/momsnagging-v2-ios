import Domain
import SwiftUI

enum OnboardingPage: Int, CaseIterable {
    case schedule
    case recommendation
    case nagging
    case personality
    case more

    var next: OnboardingPage? {
        OnboardingPage(rawValue: rawValue + 1)
    }

    var title: LocalizedStringResource {
        switch self {
        case .schedule: "습관/할일 추가"
        case .recommendation: "추천 습관"
        case .nagging: "잔소리 알림"
        case .personality: "엄마 성격 세 가지"
        case .more: "기타 기능"
        }
    }

    /// 말풍선 옆에서 말하는 얼굴
    var face: Face {
        self == .more ? .winkingMom : .mom(.warm)
    }

    var message: LocalizedStringResource {
        switch self {
        case .schedule: "습관도 할 일도 여기 다 적어 두렴."
        case .recommendation: "뭘 할지 모르겠으면 추천 습관을 보렴."
        case .nagging: "시간이 되면 엄마가 잊지 않고 잔소리해 줄게."
        case .personality: "어떤 엄마가 좋은지 네가 골라 보렴."
        case .more: "한 주가 끝나면 성적표도 나온단다!"
        }
    }
}

/// 화면을 간단히 흉내 낸 그림
struct OnboardingIllustration: View {
    let page: OnboardingPage

    var body: some View {
        switch page {
        case .schedule: ScheduleIllustration()
        case .recommendation: RecommendationIllustration()
        case .nagging: NaggingIllustration()
        case .personality: PersonalityIllustration()
        case .more: MoreIllustration()
        }
    }
}

private struct ScheduleIllustration: View {
    private let rows: [(isDone: Bool, timing: LocalizedStringResource, badge: LocalizedStringResource?,
                        title: LocalizedStringResource)] = [
        (true, "눈 뜨자마자", nil, "물 한 잔 마시기"),
        (false, "퇴근할 때", "할일", "세탁소 들르기"),
        (false, "자기 전", "3회", "책 열 쪽 읽기")
    ]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(rows.indices, id: \.self) { index in
                let row = rows[index]
                HStack(spacing: 10) {
                    Image(systemName: row.isDone ? "checkmark.square.fill" : "square")
                        .foregroundStyle(row.isDone ? .brand : .textDisabled)
                    Text(row.timing)
                        .font(.app(.caption))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.surfaceMuted, in: .rect(cornerRadius: 6))
                    if let badge = row.badge {
                        Text(badge)
                            .font(.app(.caption))
                            .padding(4)
                            .background(.highlightLight, in: .rect(cornerRadius: 4))
                    }
                    Text(row.title)
                        .font(.app(.label))
                    Spacer(minLength: 0)
                }
                .foregroundStyle(row.isDone ? .textTertiary : .textPrimary)
                .padding(14)
                if index < rows.count - 1 {
                    Divider().overlay(.divider)
                }
            }
        }
        .illustrationCard()
        .decorative()
    }
}

private struct RecommendationIllustration: View {
    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(HabitCategory.allCases, id: \.self) { category in
                VStack(alignment: .leading, spacing: 0) {
                    Text(category.name)
                        .font(.app(.labelStrong))
                        .foregroundStyle(.textPrimary)
                    Image(category.image)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .padding(12)
                .background(category.color, in: .rect(cornerRadius: 12))
            }
        }
        .decorative()
    }
}

private struct NaggingIllustration: View {
    var body: some View {
        HStack(spacing: 12) {
            FaceView(face: .mom(.warm), size: 44)
            VStack(alignment: .leading, spacing: 4) {
                Text("물 한 잔 마시기")
                    .font(.app(.labelStrong))
                Text("우리 딸, 눈 떴으면 물부터 마셔야지~")
                    .font(.app(.label))
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(.textPrimary)
        .padding(16)
        .illustrationCard()
        .decorative()
    }
}

private struct PersonalityIllustration: View {
    var body: some View {
        VStack(spacing: 12) {
            ForEach(MomPersonality.allCases, id: \.self) { personality in
                HStack(spacing: 12) {
                    FaceView(face: .mom(personality), size: 48)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(personality.name)
                            .font(.app(.labelStrong))
                        Text(personality.example(for: String(localized: "딸")))
                            .font(.app(.label))
                            .foregroundStyle(.textSecondary)
                    }
                    Spacer(minLength: 0)
                }
                .foregroundStyle(.textPrimary)
                .padding(14)
                .background(.surfaceMuted, in: .rect(cornerRadius: 12))
                .accessibilityElement(children: .combine)
            }
        }
    }
}

private struct MoreIllustration: View {
    private let features: [(name: LocalizedStringResource, image: ImageResource)] = [
        ("성적표", .featureReportCard), ("주간 평가", .featureWeeklyGrade), ("일기장", .featureDiary)
    ]

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            ForEach(features, id: \.image) { feature in
                VStack(spacing: 10) {
                    Image(feature.image)
                        .resizable()
                        .scaledToFit()
                        .padding(13)
                        .frame(width: 92, height: 92)
                        .background(.surface, in: .circle)
                        .clipShape(.circle)
                        .shadow(color: .textPrimary.opacity(0.1), radius: 6, y: 2)
                        .accessibilityHidden(true)
                    Text(feature.name)
                        .font(.app(.labelStrong))
                        .foregroundStyle(.textPrimary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.top, 16)
    }
}

private extension View {
    /// 화면을 흉내 낸 그림이라 VoiceOver로 읽지 않고, 모양이 깨지지 않을 만큼만 글자를 키운다.
    func decorative() -> some View {
        dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .accessibilityHidden(true)
    }

    func illustrationCard() -> some View {
        background {
            RoundedRectangle(cornerRadius: 16)
                .fill(.surface)
                .shadow(color: .textPrimary.opacity(0.1), radius: 10, y: 4)
        }
    }
}
