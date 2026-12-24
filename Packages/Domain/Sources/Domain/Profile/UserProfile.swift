/// 호칭 설정을 끝내면 생긴다. 없으면 온보딩부터 보여준다.
public struct UserProfile: Hashable, Sendable {
    /// 엄마와 함께한 첫날. 성적과 통계를 이 날부터 센다. (R10, R12)
    public let installedDay: CalendarDay
    public var nickname: Nickname
    /// 직접 쓴 각오 한마디. 비워 두면 `nil`이다.
    public private(set) var resolution: String?
    public var personality: MomPersonality
    public var naggingSettings: NaggingSettings

    public init(
        installedDay: CalendarDay,
        nickname: Nickname,
        resolution: String? = nil,
        personality: MomPersonality = .warm,
        naggingSettings: NaggingSettings = NaggingSettings()
    ) {
        self.installedDay = installedDay
        self.nickname = nickname
        self.resolution = resolution
        self.personality = personality
        self.naggingSettings = naggingSettings
    }
}

extension UserProfile {
    public static let resolutionLimit = 30

    /// 비워서 저장하면 지운다. 너무 길면 바꾸지 않고 `false`를 돌려준다.
    public mutating func setResolution(_ text: LimitedText) -> Bool {
        guard !text.isTooLong else { return false }
        resolution = text.value
        return true
    }

    /// 별점을 부탁해도 되는지. 설치하고 3일이 지나야 한다.
    public func canAskForReview(on day: CalendarDay) -> Bool {
        day >= installedDay.adding(days: 3)
    }
}
