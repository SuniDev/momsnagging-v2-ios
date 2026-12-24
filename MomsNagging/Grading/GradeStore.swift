import Domain
import Observation

/// 새로 정해져서 홈에서 한 번 보여줄 것 (R10, R11)
enum GradeNews: Hashable {
    case lastWeek(WeeklyGrade)
    case award(Award)
}

/// 화면이 함께 쓰는 주간 평가 등급과 상장
@Observable
final class GradeStore {
    private(set) var book: GradeBook
    /// 앞에서부터 하나씩 보여준다.
    private(set) var news: [GradeNews] = []
    var isSaveErrorPresented = false

    private let repository: any GradeRepository

    init(repository: any GradeRepository) throws {
        self.repository = repository
        book = try repository.load()
    }

    /// 저장된 것이 밖에서 바뀌었을 때 다시 읽는다.
    func reload() throws {
        book = try repository.load()
        news = []
    }

    /// 끝난 주의 등급을 정하고 바로 저장한다. 저장하지 못하면 다음에 앱을 열 때 다시 정한다.
    func settle(_ schedule: Schedule, for profile: UserProfile, today: CalendarDay) {
        var changed = book
        let settlement = changed.settle(schedule, installedOn: profile.installedDay, today: today)
        guard changed != book else { return }
        do {
            try repository.save(changed, replacing: book)
            book = changed
            news += [
                settlement.lastWeek.map { .lastWeek($0.grade) },
                settlement.newAward.map { .award($0) }
            ].compactMap(\.self)
        } catch {
            isSaveErrorPresented = true
        }
    }

    func dismissNews() {
        if !news.isEmpty { news.removeFirst() }
    }
}
