import Domain
import SwiftUI

/// 목록의 한 줄
struct ScheduleRow<MenuContent: View>: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .caption) private var timingWidth: CGFloat = 80

    let item: ScheduleItem
    /// 순서를 바꾸는 중이거나 성적표처럼 보기만 하는 곳
    let isReadOnly: Bool
    let onToggle: () -> Void
    @ViewBuilder let menu: MenuContent

    private var style: Style { Style(item.status) }

    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: 12) {
                Button(action: onToggle) {
                    CheckBox(status: item.status)
                        .padding(.leading, 20)
                        .padding(.vertical, 18)
                        .contentShape(.rect)
                }
                .buttonStyle(.steady)
                .disabled(isReadOnly || item.status == .postponed || item.status == .skipped)

                // 글자가 아주 크면 옆으로 나란히 놓을 자리가 없다.
                if dynamicTypeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 8) {
                        // 수행 시간이 잘릴 만큼 좁으면 종류를 다음 줄로 내린다.
                        ViewThatFits(in: .horizontal) {
                            HStack(spacing: 8) {
                                timing
                                kindTag
                            }
                            VStack(alignment: .leading, spacing: 8) {
                                timing
                                kindTag
                            }
                        }
                        title.lineLimit(nil)
                    }
                    .padding(.vertical, 12)
                } else {
                    timing.frame(width: timingWidth)
                    HStack(spacing: 8) {
                        kindTag
                        title.lineLimit(2)
                    }
                    .padding(.vertical, 10)
                }
                Spacer(minLength: 0)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(spokenLabel)
            .accessibilityValue(Text(statusText))

            if !isReadOnly {
                Menu {
                    menu
                } label: {
                    Image(.iconMore)
                        .foregroundStyle(.textSecondary)
                        .frame(width: 48, height: 48)
                        .contentShape(.rect)
                }
                .tint(.textPrimary)
                .accessibilityLabel("\(item.details.title) 더보기")
            }
        }
        .frame(minHeight: 60)
        .listRowInsets(EdgeInsets())
        .listRowBackground(style.background)
        .listRowSeparatorTint(.divider)
        .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
        // 순서를 바꿀 때 손잡이 밑에도 줄이 이어지게 넉넉히 늘린다.
        .alignmentGuide(.listRowSeparatorTrailing) { $0.width + 100 }
    }

    private var timing: some View {
        Text(verbatim: item.details.timing)
            .font(.app(.caption))
            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
            .multilineTextAlignment(.center)
            // 줄 높이를 정할 때 한 줄로 줄어들어 잘리지 않게 한다.
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(style.text)
            .padding(.horizontal, 8)
            .padding(.vertical, 7)
            .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? nil : .infinity)
            .background(style.chip, in: .rect(cornerRadius: 8))
    }

    @ViewBuilder
    private var kindTag: some View {
        if item.status == .pending {
            KindTag(kind: item.kind)
        } else {
            KindTag(kind: item.kind, colors: (style.text, style.chip))
        }
    }

    private var title: some View {
        Text(verbatim: item.details.title)
            .font(.app(.labelStrong))
            .foregroundStyle(style.text)
    }

    private var spokenLabel: String {
        [item.details.title, item.kind.tagText, item.details.timing].compactMap(\.self).joined(separator: ", ")
    }

    private var statusText: LocalizedStringResource {
        switch item.status {
        case .pending: "안 함"
        case .completed: "완료"
        case .postponed: "미룸"
        case .skipped: "건너뜀"
        }
    }

    /// 상태마다 다른 색
    private struct Style {
        let background: Color
        let chip: Color
        let text: Color

        init(_ status: ScheduleItem.Status) {
            switch status {
            case .pending: (background, chip, text) = (.surface, .surfaceMuted, .textPrimary)
            case .completed: (background, chip, text) = (.surfaceMuted, .outline, .textSecondary)
            case .postponed, .skipped: (background, chip, text) = (.highlightSoft, .highlightLight, .textPrimary)
            }
        }
    }
}

extension ScheduleRow where MenuContent == EmptyView {
    /// 보기만 하는 줄
    init(item: ScheduleItem) {
        self.init(item: item, isReadOnly: true, onToggle: {}, menu: { EmptyView() })
    }
}

/// 할 일인지 N회 습관인지 알려주는 표시. 요일 습관에는 아무것도 없다. (R2)
struct KindTag: View {
    let kind: ScheduleItem.Kind
    /// 비우면 종류마다 정해진 색을 쓴다.
    var colors: (text: Color, background: Color)?

    var body: some View {
        if let text = kind.tagText {
            let colors = colors ?? (kind == .todo ? (.surface, .brand) : (.textPrimary, .highlightMedium))
            Text(verbatim: text)
                .font(.app(.caption))
                .fixedSize()
                .foregroundStyle(colors.text)
                .padding(.horizontal, 4)
                .padding(.vertical, 5)
                .background(colors.background, in: .rect(cornerRadius: 4))
        }
    }
}

private extension ScheduleItem.Kind {
    var tagText: String? {
        switch self {
        case .todo: String(localized: "할일")
        case .habit(.timesPerWeek(let count)): String(localized: "\(count)회")
        case .habit(.weekdays): nil
        }
    }
}

private struct CheckBox: View {
    @ScaledMetric(relativeTo: .subheadline) private var size: CGFloat = 24

    let status: ScheduleItem.Status

    var body: some View {
        RoundedRectangle(cornerRadius: size / 4)
            .fill(fill)
            .strokeBorder(status == .pending ? .textDisabled : .clear)
            .frame(width: size, height: size)
            .overlay {
                if let symbol {
                    Image(systemName: symbol)
                        .resizable()
                        .scaledToFit()
                        .fontWeight(.semibold)
                        .padding(size / 4)
                        .foregroundStyle(status == .completed ? .surface : .textPrimary)
                        .accessibilityHidden(true)
                }
            }
    }

    private var fill: Color {
        switch status {
        case .pending: .surface
        case .completed: .brand
        case .postponed, .skipped: .highlight
        }
    }

    private var symbol: String? {
        switch status {
        case .pending: nil
        case .completed: "checkmark"
        case .postponed, .skipped: "arrow.right"
        }
    }
}
