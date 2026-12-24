#if DEBUG
import Domain
import SwiftUI

/// 색과 글꼴, 그림을 한눈에 확인하는 개발용 화면. 출시 빌드에는 들어가지 않는다.
struct DesignCatalogView: View {
    private let colors: [(name: String, color: Color)] = [
        ("Brand", .brand), ("BrandMedium", .brandMedium), ("BrandLight", .brandLight), ("BrandSoft", .brandSoft),
        ("Highlight", .highlight), ("HighlightMedium", .highlightMedium),
        ("HighlightLight", .highlightLight), ("HighlightSoft", .highlightSoft),
        ("TextPrimary", .textPrimary), ("TextSecondary", .textSecondary),
        ("TextTertiary", .textTertiary), ("TextDisabled", .textDisabled),
        ("Surface", .surface), ("SurfaceMuted", .surfaceMuted), ("Divider", .divider), ("Outline", .outline),
        ("Danger", .danger), ("Positive", .positive)
    ]

    private let faces: [Face] = [
        .mom(.warm), .mom(.cool), .mom(.angry), .expression(.smiling),
        .expression(.unknown), .winkingMom, .son, .daughter, .other
    ]
    private let icons: [ImageResource] = [
        .iconHome, .iconReportCard, .iconMy, .iconList, .iconDiary, .iconDiaryWrite, .iconMedal,
        .iconSettings, .iconEditMessage, .iconEdit, .iconDelete, .iconPostpone, .iconSkip, .iconUndo,
        .iconAddHabit, .iconAddTodo, .iconPlus, .iconMore, .iconTip
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                artwork
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(AppFont.allCases, id: \.self) { style in
                        Text(verbatim: "엄마의 잔소리 123 · \(style) \(Int(style.size))")
                            .font(.app(style))
                    }
                }

                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 16) {
                    ForEach(colors, id: \.name) { item in
                        VStack(spacing: 6) {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(item.color)
                                .stroke(.outline)
                                .frame(height: 48)
                            Text(verbatim: item.name)
                                .font(.app(.caption))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                    }
                }
            }
            .foregroundStyle(.textPrimary)
            .padding(20)
        }
        .background(.surface)
        .screenTitle("색 · 글꼴 · 그림")
    }

    @ViewBuilder
    private var artwork: some View {
        grid(5) {
            ForEach(faces.indices, id: \.self) { FaceView(face: faces[$0], size: 56) }
        }
        grid(7) {
            ForEach(icons, id: \.self) { Image($0).frame(height: 28) }
        }
        grid(3) {
            ForEach(HabitCategory.allCases, id: \.self) { category in
                Image(category.image)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 64)
                    .frame(maxWidth: .infinity)
                    .padding(8)
                    .background(category.color, in: .rect(cornerRadius: 8))
            }
        }
        grid(2) {
            ForEach(WeeklyGrade.allCases, id: \.self) { GradeBadge(grade: $0) }
        }
        grid(4) {
            ForEach(Award.allCases, id: \.self) { AwardBadge(award: $0, nickname: .son, size: 80) }
        }
        grid(4) {
            ForEach(Award.allCases, id: \.self) {
                AwardBadge(award: $0, nickname: .daughter, isEarned: false, size: 80)
            }
        }
    }

    private func grid(_ count: Int, @ViewBuilder content: () -> some View) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: count), spacing: 16, content: content)
    }
}

#Preview {
    NavigationStack {
        DesignCatalogView()
    }
}
#endif
