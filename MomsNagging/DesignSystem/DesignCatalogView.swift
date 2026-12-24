#if DEBUG
import SwiftUI

/// 색과 글꼴을 한눈에 확인하는 개발용 화면. 출시 빌드에는 들어가지 않는다.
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

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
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
        .screenTitle("색 · 글꼴")
    }
}

#Preview {
    NavigationStack {
        DesignCatalogView()
    }
}
#endif
