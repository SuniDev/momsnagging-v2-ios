/// 엄마 성격. 앱의 문구와 잔소리 말투가 달라진다.
public enum MomPersonality: String, CaseIterable, Codable, Sendable {
    /// 다정한 엄마
    case warm
    /// 냉정한 엄마
    case cool
    /// 화가 많은 엄마
    case angry
}
