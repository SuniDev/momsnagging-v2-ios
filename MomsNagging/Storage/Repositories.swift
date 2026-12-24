import Domain

/// 화면은 SwiftData를 직접 쓰지 않고 아래 프로토콜로만 읽고 쓴다.
protocol ProfileRepository {
    /// 호칭 설정을 끝내지 않았으면 `nil`이다.
    func load() throws -> UserProfile?
    func save(_ profile: UserProfile) throws
}

protocol ScheduleRepository {
    func load() throws -> Schedule
    /// 달라진 할 일과 습관만 저장한다. 중간에 실패하면 아무것도 바뀌지 않는다.
    func save(_ schedule: Schedule, replacing old: Schedule) throws
}
