import Domain
import Observation

/// 화면이 함께 쓰는 호칭과 엄마 성격
@Observable
final class ProfileStore {
    /// 호칭 설정을 끝내지 않았으면 `nil`이다.
    private(set) var profile: UserProfile?
    var isSaveErrorPresented = false

    private let repository: any ProfileRepository

    init(repository: any ProfileRepository) throws {
        self.repository = repository
        profile = try repository.load()
    }

    /// 저장된 것이 밖에서 바뀌었을 때 다시 읽는다.
    func reload() throws {
        profile = try repository.load()
    }

    /// 호칭 설정을 끝낸다. 이날이 엄마와 함께한 첫날이다.
    func start(nickname: Nickname, today: CalendarDay) {
        save(UserProfile(installedDay: today, nickname: nickname))
    }

    /// 바꾸고 바로 저장한다. 저장하지 못하면 그대로 둔다.
    func update(_ change: (inout UserProfile) -> Void) {
        guard var changed = profile else { return }
        change(&changed)
        if changed != profile { save(changed) }
    }

    private func save(_ newProfile: UserProfile) {
        do {
            try repository.save(newProfile)
            profile = newProfile
        } catch {
            isSaveErrorPresented = true
        }
    }
}
