import Domain
import Observation

/// 화면이 함께 쓰는 일기
@Observable
final class DiaryStore {
    private(set) var diaries: [CalendarDay: Diary]
    var isSaveErrorPresented = false

    private let repository: any DiaryRepository

    init(repository: any DiaryRepository) throws {
        self.repository = repository
        diaries = try Self.diaries(in: repository)
    }

    /// 저장된 것이 밖에서 바뀌었을 때 다시 읽는다.
    func reload() throws {
        diaries = try Self.diaries(in: repository)
    }

    private static func diaries(in repository: any DiaryRepository) throws -> [CalendarDay: Diary] {
        Dictionary(try repository.load().map { ($0.day, $0) }) { first, _ in first }
    }

    /// 저장하지 못하면 그대로 두고 `false`를 돌려준다.
    func save(_ diary: Diary) -> Bool {
        attempt {
            try repository.save(diary)
            diaries[diary.day] = diary
        }
    }

    func delete(on day: CalendarDay) {
        _ = attempt {
            try repository.delete(on: day)
            diaries[day] = nil
        }
    }

    private func attempt(_ change: () throws -> Void) -> Bool {
        do {
            try change()
            return true
        } catch {
            isSaveErrorPresented = true
            return false
        }
    }
}
