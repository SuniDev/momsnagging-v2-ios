import Domain
import SwiftUI

/// 한 달 달력. 칸마다 무엇을 보여줄지는 쓰는 화면이 정한다.
struct MonthCalendar<DayContent: View>: View {
    private let day: CalendarDay
    private let dayContent: (CalendarDay) -> DayContent

    @State private var month: Month

    /// - Parameter day: 이 날짜가 있는 달을 보여준다. 다른 달로 넘겨 볼 수 있다.
    init(showing day: CalendarDay, @ViewBuilder dayContent: @escaping (CalendarDay) -> DayContent) {
        self.day = day
        self.dayContent = dayContent
        _month = State(initialValue: Month(containing: day))
    }

    var body: some View {
        VStack(spacing: 8) {
            MonthSwitcher(month: $month)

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
                            dayContent(day)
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
        .onChange(of: day) {
            if !month.contains(day) { month = Month(containing: day) }
        }
    }
}

extension MonthCalendar where DayContent == DayButton {
    /// 날짜 하나를 고르는 달력
    init(selectedDay: CalendarDay, today: CalendarDay, onSelect: @escaping (CalendarDay) -> Void) {
        self.init(showing: selectedDay) { day in
            DayButton(day: day, isSelected: day == selectedDay, isToday: day == today, showsWeekday: false) {
                onSelect(day)
            }
        }
    }
}

/// 보고 있는 달과 앞뒤 달로 가는 버튼
struct MonthSwitcher: View {
    @Binding var month: Month

    var body: some View {
        HStack(spacing: 16) {
            button("이전 달", symbol: "chevron.left") { month = month.previous }
            Text("\(String(month.year))년 \(month.month)월")
                .font(.app(.bodyStrong))
                .foregroundStyle(.textPrimary)
                .accessibilityAddTraits(.isHeader)
            button("다음 달", symbol: "chevron.right") { month = month.next }
        }
    }

    private func button(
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
