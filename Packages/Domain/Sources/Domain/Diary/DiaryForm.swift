/// 일기 쓰기 화면의 입력값
public struct DiaryForm: Hashable, Sendable {
    public let day: CalendarDay
    public var title: LimitedText
    public var content: LimitedText

    /// - Parameter diary: 그 날짜에 이미 쓴 일기. 없으면 새로 쓴다.
    public init(day: CalendarDay, editing diary: Diary?) {
        self.day = day
        title = LimitedText(diary?.title ?? "", limit: 30)
        content = LimitedText(diary?.content ?? "", limit: 1_000)
    }

    /// 저장할 일기. 제목과 내용을 모두 맞게 쓰고, 처음과 달라져야 생긴다.
    public func diary(replacing initial: DiaryForm) -> Diary? {
        guard hasChanges(from: initial), let title = title.value, let content = content.value else { return nil }
        return Diary(day: day, title: title, content: content)
    }

    /// 앞뒤 공백만 달라진 것은 바꾼 것으로 보지 않는다.
    public func hasChanges(from initial: DiaryForm) -> Bool {
        title.text != initial.title.text || content.text != initial.content.text
    }
}
