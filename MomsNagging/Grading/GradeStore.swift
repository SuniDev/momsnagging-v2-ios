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
        changed.settle(schedule, installedOn: profile.installedDay, today: today)
        if changed != book {
            do {
                try repository.save(changed, replacing: book)
                book = changed
            } catch {
                isSaveErrorPresented = true
                return
            }
        } else if !news.isEmpty {
            // 이미 보여주고 있으니 처음부터 다시 보여주지 않는다.
            return
        }
        let unseen = book.news(on: today)
        news = [
            unseen.lastWeek.map { .lastWeek($0) },
            unseen.newAward.map { .award($0) }
        ].compactMap(\.self)
    }

    /// 다 보기 전에 앱이 꺼지면 다음에 다시 보여준다.
    func dismissNews() {
        guard !news.isEmpty else { return }
        news.removeFirst()
        guard news.isEmpty else { return }

        var seen = book
        seen.markNewsSeen()
        // 저장하지 못해도 다음에 한 번 더 보여줄 뿐이라 알리지 않는다.
        guard (try? repository.save(seen, replacing: book)) != nil else { return }
        book = seen
    }
}
