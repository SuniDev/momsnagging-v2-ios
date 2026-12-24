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
