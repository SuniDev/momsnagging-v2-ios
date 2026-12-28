import Observation
import SwiftData

/// 저장된 기록을 열어 둔다. 열지 못했으면 기록을 지우지 않고, 다시 필요할 때 또 열어 본다.
///
/// 저장 파일은 기기를 켜고 처음 잠금을 풀 때까지 읽을 수 없다. 그 전에 뒤에서 켜진 앱이
/// 잠금을 푼 뒤에도 계속 못 연 채로 남지 않게 한다.
@Observable
final class StoreLoader {
    /// 아직 열지 못했으면 `nil`이다.
    private(set) var stores: AppStores?
    private let openContainer: () throws -> ModelContainer

    init(openContainer: @escaping () throws -> ModelContainer = { try .momsNagging() }) {
        self.openContainer = openContainer
        loadIfNeeded()
    }

    /// 이미 열었으면 그대로 돌려준다. 다시 열면 화면과 알림이 서로 다른 값을 보게 된다.
    @discardableResult
    func loadIfNeeded() -> AppStores? {
        if stores == nil { stores = try? AppStores(container: openContainer()) }
        return stores
    }
}

/// 화면이 함께 쓰는 값들. 모두 같은 저장 파일을 쓴다.
struct AppStores {
    let profile: ProfileStore
    let schedule: ScheduleStore
    let grades: GradeStore
    let diaries: DiaryStore
    let naggingKeeper: NaggingKeeper
    let scheduleActionPerformer: ScheduleActionPerformer
    private let container: ModelContainer

    init(container: ModelContainer) throws {
        self.container = container
        profile = try ProfileStore(repository: SwiftDataProfileRepository(container: container))
        schedule = try ScheduleStore(repository: SwiftDataScheduleRepository(container: container))
        grades = try GradeStore(repository: SwiftDataGradeRepository(container: container))
        diaries = try DiaryStore(repository: SwiftDataDiaryRepository(container: container))
        naggingKeeper = NaggingKeeper(profile: profile, schedule: schedule, grades: grades)
        scheduleActionPerformer = ScheduleActionPerformer(schedule: schedule, naggingKeeper: naggingKeeper)
    }

    func eraseAll() throws {
        try container.mainContext.eraseAll()
        try profile.reload()
        try schedule.reload()
        try grades.reload()
        try diaries.reload()
    }
}
