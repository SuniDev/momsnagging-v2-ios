/// 잔소리 알림을 종류마다 켜고 끄는 설정. 일정에 정해 둔 알림 시각은 건드리지 않는다. (R13)
public struct NaggingSettings: Hashable, Sendable {
    public var todos: Bool
    public var habits: Bool
    public var weeklyReport: Bool
    /// 정기 잔소리와 사흘 연속 안 했을 때의 잔소리
    public var others: Bool

    public init(todos: Bool = true, habits: Bool = true, weeklyReport: Bool = true, others: Bool = true) {
        self.todos = todos
        self.habits = habits
        self.weeklyReport = weeklyReport
        self.others = others
    }

    /// 네 가지가 모두 켜져 있을 때만 켜진 것이다. 바꾸면 네 가지가 함께 바뀐다.
    public var isAllOn: Bool {
        get { todos && habits && weeklyReport && others }
        set { self = NaggingSettings(todos: newValue, habits: newValue, weeklyReport: newValue, others: newValue) }
    }
}
