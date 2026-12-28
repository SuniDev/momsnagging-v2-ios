import Domain
import SwiftUI

/// 성적표의 달력. 날짜마다 엄마 표정을, 아래에는 고른 날의 일정을 보여준다. 보기만 한다.
struct ReportCalendarView: View {
    @Environment(ScheduleStore.self) private var scheduleStore
    @Environment(ProfileStore.self) private var profileStore
    @Environment(TodayClock.self) private var clock

    /// 오늘을 보고 있으면 `nil`이다.
    @Binding var pickedDay: CalendarDay?
    @State private var isGuideOpen = false

    private var selectedDay: CalendarDay { pickedDay ?? clock.today }

    var body: some View {
        let items = scheduleStore.schedule.items(on: selectedDay)

        List {
            Group {
                calendar
                heading
                if items.isEmpty {
                    Text("일정이 없는 날이란다.")
                        .font(.app(.body))
                        .foregroundStyle(.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 32)
                }
            }
            .listRowInsets(EdgeInsets())
            .listRowSeparator(.hidden)
            .listRowBackground(Color.surface)

            ForEach(items) { ScheduleRow(item: $0) }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .environment(\.defaultMinListRowHeight, 0)
        // 다른 화면에 다녀오면 설명을 닫아 둔다.
        .onDisappear { isGuideOpen = false }
    }

    private var calendar: some View {
        VStack(spacing: 0) {
            if isGuideOpen {
                ExpressionGuide()
                    .padding(.horizontal, 24)
                    .padding(.vertical, 8)
                    .transition(.opacity)
            }
            MonthCalendar(showing: selectedDay) { day in
                ExpressionDayButton(
                    day: day, expression: expression(on: day),
                    isSelected: day == selectedDay, isToday: day == clock.today
                ) { pickedDay = day == clock.today ? nil : day }
            }
            .overlay(alignment: .topTrailing) {
                Button("표정의 뜻", image: .iconTip) {
                    withAnimation(.snappy) { isGuideOpen.toggle() }
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.plain)
                .foregroundStyle(isGuideOpen ? .brand : .textSecondary)
                .frame(width: 44, height: 44)
                .contentShape(.rect)
                .padding(.trailing, 10)
            }
        }
    }

    /// 아직 오지 않은 날에는 표정이 없다. (R8)
    private func expression(on day: CalendarDay) -> MomExpression? {
        guard let profile = profileStore.profile, day <= clock.today else { return nil }
        return scheduleStore.schedule.expression(on: day, installedOn: profile.installedDay, today: clock.today)
    }

    private var heading: some View {
        VStack(spacing: 0) {
            Text(verbatim: selectedDay.fullText)
                .font(.app(.bodyStrong))
                .foregroundStyle(.textPrimary)
                .accessibilityLabel(Text(verbatim: selectedDay.spokenText))
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
            Divider()
        }
    }
}

/// 달력의 하루. 날짜 아래에 엄마 표정을 보여준다.
private struct ExpressionDayButton: View {
    @ScaledMetric(relativeTo: .caption) private var faceSize: CGFloat = 34

    let day: CalendarDay
    let expression: MomExpression?
    let isSelected: Bool
    let isToday: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(verbatim: "\(day.day)")
                    .font(.app(.caption))
                    .foregroundStyle(numberColor)
                Group {
                    if let expression {
                        FaceView(face: .expression(expression), size: faceSize)
                    } else {
                        Color.clear
                    }
                }
                .frame(width: faceSize, height: faceSize)
            }
            .padding(.vertical, 5)
            .frame(maxWidth: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 8)
                    .fill(isToday ? .divider : .clear)
                    .strokeBorder(isSelected ? .brand : .clear, lineWidth: 1.5)
                    .padding(.horizontal, 3)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(expression == nil)
        .accessibilityLabel(Text(verbatim: day.spokenText))
        .accessibilityValue(expression.map { Text($0.name) } ?? Text(verbatim: ""))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var numberColor: Color {
        if expression == nil { return .textTertiary }
        return day.weekday == .sunday ? .danger : .textPrimary
    }
}

/// 표정마다 무슨 뜻인지 (R8)
private struct ExpressionGuide: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("수행률에 따라 엄마의 표정이 달라진단다.")
                .font(.app(.labelStrong))
                .foregroundStyle(.textPrimary)
                .multilineTextAlignment(.center)
            HStack(alignment: .top, spacing: 4) {
                ForEach([MomExpression.smiling, .neutral, .angry, .unknown], id: \.self) { expression in
                    VStack(spacing: 6) {
                        FaceView(face: .expression(expression), size: 36)
                        Text(expression.name)
                            .font(.app(.caption))
                            .foregroundStyle(.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .calendarTextSize()
            Text("오늘은 하나라도 해낼 때까지 물음표란다.")
                .font(.app(.label))
                .foregroundStyle(.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(16)
        .background(.highlightSoft, in: .rect(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }
}
