/// 일기. 하루에 하나다.
public struct Diary: Hashable, Sendable {
    public let day: CalendarDay
    public let title: String
    public let content: String

    public init(day: CalendarDay, title: String, content: String) {
        self.day = day
        self.title = title
        self.content = content
    }
}
