import Domain
import SwiftUI

/// 월요일부터 일요일까지 한 주. 옆으로 넘기면 앞뒤 주의 같은 요일로 옮겨간다.
struct WeekCalendar: View {
    let selectedDay: CalendarDay
    let today: CalendarDay
    let onSelect: (CalendarDay) -> Void

    /// 앞뒤로 약 10년. 더 먼 날짜를 월간 달력에서 고르면 그 주가 새 기준이 된다.
    private static let offsets = -520...520
    @State private var baseMonday: CalendarDay
    /// 기준 주에서 몇 주 떨어진 주를 보고 있는지
    @State private var visibleOffset: Int?

    init(selectedDay: CalendarDay, today: CalendarDay, onSelect: @escaping (CalendarDay) -> Void) {
        self.selectedDay = selectedDay
        self.today = today
        self.onSelect = onSelect
        _baseMonday = State(initialValue: selectedDay.startOfWeek)
        _visibleOffset = State(initialValue: 0)
    }

    private var selectedOffset: Int {
        baseMonday.days(until: selectedDay.startOfWeek) / 7
    }

    var body: some View {
        // 보이지 않는 한 주로 높이를 정하고, 그 위에 넘길 수 있는 달력을 얹는다.
        week(selectedDay.startOfWeek)
            .hidden()
            .overlay {
                ScrollView(.horizontal) {
                    LazyHStack(spacing: 0) {
                        ForEach(Self.offsets, id: \.self) { offset in
                            week(baseMonday.adding(days: offset * 7))
                                .containerRelativeFrame(.horizontal)
                                // 숨기지 않으면 VoiceOver가 다음 주로 끝없이 넘어가 목록에 닿지 못한다.
                                .accessibilityHidden(offset != visibleOffset)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.paging)
                .scrollPosition(id: $visibleOffset)
                .scrollIndicators(.hidden)
            }
            .onChange(of: visibleOffset) {
                guard let visibleOffset, visibleOffset != selectedOffset else { return }
                onSelect(selectedDay.adding(days: (visibleOffset - selectedOffset) * 7))
            }
            .onChange(of: selectedDay) {
                // 자정이 지나 저절로 다음 주로 넘어갔을 때
                if visibleOffset != selectedOffset { visibleOffset = selectedOffset }
            }
            .calendarTextSize()
    }

    private func week(_ monday: CalendarDay) -> some View {
        HStack(spacing: 0) {
            ForEach(Week(containing: monday).days, id: \.self) { day in
                DayButton(
                    day: day, isSelected: day == selectedDay, isToday: day == today, showsWeekday: true
                ) { onSelect(day) }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
    }
}
