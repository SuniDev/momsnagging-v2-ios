import Foundation
import SwiftData

typealias ProfileModel = StorageSchemaV1.ProfileModel
typealias TodoModel = StorageSchemaV1.TodoModel
typealias HabitModel = StorageSchemaV1.HabitModel
typealias HabitPlanModel = StorageSchemaV1.HabitPlanModel
typealias HabitRecordModel = StorageSchemaV1.HabitRecordModel
typealias GradeModel = StorageSchemaV1.GradeModel
typealias DiaryModel = StorageSchemaV1.DiaryModel

/// 저장 모양의 첫 버전. 출시한 뒤에 모양을 바꾸려면 이 파일을 고치지 않고 다음 버전을 만든다.
///
/// 나중에 iCloud 동기화를 붙일 수 있게 고유 제약을 쓰지 않고, 속성에는 기본값을 주고, 관계는 옵셔널로 둔다.
/// 날짜는 `20261225`처럼 연 · 월 · 일을 이어 붙인 정수로 저장한다. (R1)
nonisolated enum StorageSchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [
            ProfileModel.self, TodoModel.self, HabitModel.self, HabitPlanModel.self, HabitRecordModel.self,
            GradeModel.self, DiaryModel.self
        ]
    }

    @Model
    final class ProfileModel {
        var createdAt: Date = Date.now
        var installedDay: Int = 0
        var nicknameKind: String = ""
        /// 직접 쓴 호칭. 아들이나 딸이면 비어 있다.
        var customNickname: String = ""
        /// 비워 두면 `nil`이다.
        var resolution: String?
        var personality: String = ""
        var todoNaggings: Bool = true
        var habitNaggings: Bool = true
        var weeklyReportNaggings: Bool = true
        var otherNaggings: Bool = true

        init() {}
    }

    @Model
    final class TodoModel {
        var id: UUID = UUID()
        var createdAt: Date = Date.now
        var day: Int = 0
        var title: String = ""
        var timing: String = ""
        /// 알림 시각을 자정부터 센 분으로 바꾼 값
        var reminderMinute: Int?
        var status: String = ""
        /// 미뤘을 때 다음 날 생긴 할 일
        var postponedTo: UUID?
        /// 목록에서의 자리. 작을수록 위에 있다.
        var position: Int = 0

        init(id: UUID) {
            self.id = id
        }
    }

    @Model
    final class HabitModel {
        var id: UUID = UUID()
        var createdAt: Date = Date.now
        var deletedFrom: Int?
        /// 목록에서의 자리. 작을수록 위에 있다.
        var position: Int = 0
        @Relationship(deleteRule: .cascade, inverse: \HabitPlanModel.habit)
        var plans: [HabitPlanModel]?
        @Relationship(deleteRule: .cascade, inverse: \HabitRecordModel.habit)
        var records: [HabitRecordModel]?

        init(id: UUID) {
            self.id = id
        }
    }

    @Model
    final class HabitPlanModel {
        var startDay: Int = 0
        var title: String = ""
        var timing: String = ""
        var reminderMinute: Int?
        /// 요일 습관의 요일. 월요일이 1, 일요일이 7이다.
        var weekdays: [Int] = []
        /// N회 습관의 횟수. 요일 습관이면 없다.
        var timesPerWeek: Int?
        var habit: HabitModel?

        init() {}
    }

    @Model
    final class HabitRecordModel {
        var day: Int = 0
        var kind: String = ""
        var habit: HabitModel?

        init() {}
    }

    /// 한 번 정하면 바뀌지 않는 주간 평가 등급. (R10)
    @Model
    final class GradeModel {
        /// 그 주 월요일
        var monday: Int = 0
        /// `등급 없음`으로 정한 주면 비어 있다.
        var grade: String = ""
        /// 아직 보여주지 않은 등급인지
        var isUnseen: Bool = false

        init(monday: Int, grade: String, isUnseen: Bool) {
            self.monday = monday
            self.grade = grade
            self.isUnseen = isUnseen
        }
    }

    @Model
    final class DiaryModel {
        var createdAt: Date = Date.now
        var day: Int = 0
        var title: String = ""
        var content: String = ""

        init(day: Int) {
            self.day = day
        }
    }
}
