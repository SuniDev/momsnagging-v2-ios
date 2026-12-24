/// 호칭 설정을 끝내면 생긴다. 없으면 온보딩부터 보여준다.
public struct UserProfile: Hashable, Sendable {
    /// 엄마와 함께한 첫날. 성적과 통계를 이 날부터 센다. (R10, R12)
    public let installedDay: CalendarDay
    public var nickname: Nickname
    public var personality: MomPersonality
    public var naggingSettings: NaggingSettings

    public init(
        installedDay: CalendarDay,
        nickname: Nickname,
        personality: MomPersonality = .warm,
        naggingSettings: NaggingSettings = NaggingSettings()
    ) {
        self.installedDay = installedDay
        self.nickname = nickname
        self.personality = personality
        self.naggingSettings = naggingSettings
    }
}
