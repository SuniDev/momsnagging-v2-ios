import Domain
import SwiftUI

struct MonthCalendar: View {
    let selectedDay: CalendarDay
    let today: CalendarDay
    let onSelect: (CalendarDay) -> Void

    @State private var month: Month

    init(selectedDay: CalendarDay, today: CalendarDay, onSelect: @escaping (CalendarDay) -> Void) {
        self.selectedDay = selectedDay
        self.today = today
        self.onSelect = onSelect
        _month = State(initialValue: Month(containing: selectedDay))
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 16) {
                monthButton("이전 달", symbol: "chevron.left") { month = month.previous }
                Text("\(String(month.year))년 \(month.month)월")
                    .font(.app(.bodyStrong))
                    .foregroundStyle(.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                monthButton("다음 달", symbol: "chevron.right") { month = month.next }
            }

            HStack(spacing: 0) {
                ForEach(Weekday.allCases, id: \.self) { weekday in
                    WeekdayLabel(weekday: weekday)
                        .frame(maxWidth: .infinity)
                }
            }
            .accessibilityHidden(true)

            VStack(spacing: 0) {
                ForEach(month.weeks, id: \.self) { week in
                    HStack(spacing: 0) {
                        ForEach(week.days, id: \.self) { day in
                            DayButton(
                                day: day, isSelected: day == selectedDay, isToday: day == today, showsWeekday: false
                            ) { onSelect(day) }
                                .opacity(month.contains(day) ? 1 : 0)
                                .disabled(!month.contains(day))
                                .accessibilityHidden(!month.contains(day))
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.bottom, 12)
        .calendarTextSize()
    }

    private func monthButton(
        _ label: LocalizedStringResource, symbol: String, action: @escaping () -> Void
    ) -> some View {
        Button {
            withAnimation(.snappy, action)
        } label: {
            Image(systemName: symbol)
                .foregroundStyle(.textPrimary)
                .frame(width: 44, height: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
    }
}
