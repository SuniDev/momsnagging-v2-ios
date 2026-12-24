import Domain
import SwiftUI

/// 달력의 하루. 오늘은 빨간 동그라미로, 고른 날은 분홍 바탕으로 보여준다.
struct DayButton: View {
    @ScaledMetric(relativeTo: .subheadline) private var circleSize: CGFloat = 28

    let day: CalendarDay
    let isSelected: Bool
    let isToday: Bool
    let showsWeekday: Bool
    /// 일기를 쓴 날. 노란색으로 보여준다.
    var hasDiary = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                if showsWeekday {
                    WeekdayLabel(weekday: day.weekday)
                }
                Text(verbatim: "\(day.day)")
                    .font(.app(.label))
                    .foregroundStyle(isToday ? .surface : day.weekday == .sunday ? .danger : .textPrimary)
                    .frame(width: circleSize, height: circleSize)
                    .background {
                        Circle()
                            .fill(isToday ? .brand : hasDiary ? .highlight : .clear)
                            .strokeBorder(isSelected ? .brand : .clear)
                            // 오늘은 빨간 동그라미라서, 일기를 쓰면 노란 테두리를 두른다.
                            .stroke(isToday && hasDiary ? .highlight : .clear, lineWidth: 3)
                    }
            }
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background {
                RoundedRectangle(cornerRadius: 6)
                    .fill(isSelected ? .brandSoft : .clear)
                    .padding(.horizontal, 5)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: day.spokenText))
        .accessibilityValue(Text(verbatim: spokenMarks))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var spokenMarks: String {
        [isToday ? String(localized: "오늘") : nil, hasDiary ? String(localized: "일기 있음") : nil]
            .compactMap(\.self).joined(separator: ", ")
    }
}

extension View {
    /// 일곱 칸이 한 줄에 들어가야 해서 글자가 커지는 데 한계를 둔다.
    /// 동그라미 크기도 함께 묶이도록 `DayButton` 안이 아니라 달력 바깥에 붙인다.
    func calendarTextSize() -> some View {
        dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}

struct WeekdayLabel: View {
    let weekday: Weekday

    var body: some View {
        Text(weekday.shortName)
            .font(.app(.caption))
            .foregroundStyle(weekday == .sunday ? .danger : .textPrimary)
    }
}
