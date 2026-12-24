import Foundation

/// 할 일과 습관이 함께 가지는 내용
public struct ScheduleDetails: Hashable, Codable, Sendable {
    public var title: String
    /// 목록에 보여주는 수행 시간 문구. 알림 시각과는 상관없다.
    public var timing: String
    /// 잔소리 알림 시각. 알림을 끄면 `nil`이다.
    public var reminder: TimeOfDay?

    public init(title: String, timing: String, reminder: TimeOfDay?) {
        self.title = title
        self.timing = timing
        self.reminder = reminder
    }
}

public struct TimeOfDay: Hashable, Codable, Sendable {
    public let hour: Int
    public let minute: Int

    public init(hour: Int, minute: Int) {
        self.hour = hour
        self.minute = minute
    }
}

extension TimeOfDay {
    /// 잔소리 알림은 5분 단위로 정한다.
    public static let reminderInterval = 5

    /// 어떤 순간이 그 시간대에서 몇 시 몇 분인지 구한다.
    public init(_ date: Date, in timeZone: TimeZone) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        self.init(hour: calendar.component(.hour, from: date), minute: calendar.component(.minute, from: date))
    }

    /// 이 시각 뒤로 가장 가까운 알림 시각. 자정을 넘기면 0시다.
    public var nextReminder: TimeOfDay {
        let minutes = (hour * 60 + minute) / Self.reminderInterval * Self.reminderInterval + Self.reminderInterval
        return TimeOfDay(hour: minutes / 60 % 24, minute: minutes % 60)
    }
}

extension TimeOfDay: Comparable {
    public static func < (lhs: TimeOfDay, rhs: TimeOfDay) -> Bool {
        (lhs.hour, lhs.minute) < (rhs.hour, rhs.minute)
    }
}
