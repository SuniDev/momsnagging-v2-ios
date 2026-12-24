import Domain
import SwiftUI

/// 화면 위 가운데의 날짜. 누르면 월간 달력을 펼치거나 접는다.
struct DayTitleButton: View {
    let day: CalendarDay
    let isOpen: Bool
    var showsArrow = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(verbatim: day.shortText)
                    .font(.app(.title))
                Image(systemName: "chevron.down")
                    .font(.app(.caption))
                    .rotationEffect(.degrees(isOpen ? 180 : 0))
                    .opacity(showsArrow ? 1 : 0)
            }
            .foregroundStyle(.textPrimary)
            .padding(8)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: day.spokenText))
        .accessibilityHint(isOpen ? "월간 달력 접기" : "월간 달력 펼치기")
    }
}
