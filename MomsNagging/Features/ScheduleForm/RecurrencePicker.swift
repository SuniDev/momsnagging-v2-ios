import Domain
import SwiftUI

/// 요일을 고르거나, 일주일에 몇 번 할지 고른다. (R2)
struct RecurrencePicker: View {
    @Binding var form: ScheduleForm

    var body: some View {
        VStack(spacing: 20) {
            ChoiceBar(
                choices: ScheduleForm.RecurrenceKind.allCases, selection: $form.recurrenceKind, title: \.title
            )

            HStack(spacing: 8) {
                switch form.recurrenceKind {
                case .weekdays:
                    ForEach(Weekday.allCases, id: \.self, content: weekdayButton)
                case .timesPerWeek:
                    ForEach(Recurrence.timesPerWeekRange, id: \.self, content: countButton)
                }
            }
            // 일곱 칸이 한 줄에 들어가야 한다.
            .calendarTextSize()
        }
    }

    private func weekdayButton(_ weekday: Weekday) -> some View {
        let isFixed = form.isFixed(weekday)
        return CircleButton(
            title: Text(weekday.shortName),
            isSelected: form.weekdays.contains(weekday),
            isFixed: isFixed,
            isHoliday: weekday == .sunday
        ) {
            form.toggle(weekday)
        }
        .accessibilityLabel("\(String(localized: weekday.shortName))요일")
        .accessibilityHint(isFixed ? Text("시작 날짜의 요일은 뺄 수 없단다.") : Text(verbatim: ""))
    }

    private func countButton(_ count: Int) -> some View {
        CircleButton(title: Text("\(count)회"), isSelected: form.timesPerWeek == count) {
            form.timesPerWeek = count
        }
    }
}

private extension ScheduleForm.RecurrenceKind {
    var title: LocalizedStringResource {
        switch self {
        case .weekdays: "어떤 요일?"
        case .timesPerWeek: "일주일에 몇 번 이상?"
        }
    }
}

private struct CircleButton: View {
    let title: Text
    let isSelected: Bool
    var isFixed = false
    var isHoliday = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            title
                .font(.app(isSelected ? .labelStrong : .label))
                .foregroundStyle(isHoliday && !isSelected ? .danger : .textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: 48, maxHeight: 48)
                .aspectRatio(1, contentMode: .fit)
                .background {
                    Circle()
                        .fill(isFixed ? .brandLight : isSelected ? .brandMedium : .surface)
                        .strokeBorder(isSelected ? .clear : .outline)
                }
                .frame(maxWidth: .infinity)
                .contentShape(.rect)
        }
        .buttonStyle(.steady)
        .disabled(isFixed)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
