import Domain
import SwiftUI

/// 5분 단위로 시각을 고른다. SwiftUI의 `DatePicker`는 분 간격을 정할 수 없어 UIKit 것을 쓴다.
struct ReminderPicker: UIViewRepresentable {
    @Binding var time: TimeOfDay

    /// 시각만 다루므로 서머타임이 없는 시간대로 고정한다.
    private static let timeZone = TimeZone.gmt

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> UIDatePicker {
        let picker = UIDatePicker()
        picker.datePickerMode = .time
        picker.preferredDatePickerStyle = .wheels
        picker.minuteInterval = TimeOfDay.reminderInterval
        picker.timeZone = Self.timeZone
        picker.addTarget(context.coordinator, action: #selector(Coordinator.changed), for: .valueChanged)
        return picker
    }

    func updateUIView(_ picker: UIDatePicker, context: Context) {
        context.coordinator.onChange = { time = TimeOfDay($0, in: Self.timeZone) }
        let date = Date(timeIntervalSince1970: TimeInterval(time.minutesFromMidnight * 60))
        if TimeOfDay(picker.date, in: Self.timeZone) != time { picker.date = date }
    }

    final class Coordinator: NSObject {
        var onChange: (Date) -> Void = { _ in }

        @objc func changed(_ picker: UIDatePicker) {
            onChange(picker.date)
        }
    }
}
