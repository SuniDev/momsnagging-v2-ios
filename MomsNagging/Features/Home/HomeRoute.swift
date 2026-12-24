import Domain

/// 홈에서 들어가는 화면
enum HomeRoute: Hashable {
    case addHabit(on: CalendarDay)
    case recommendedHabits(HabitCategory, on: CalendarDay)
    /// 습관 상세나 할 일 상세. 처음에 채워 둘 값을 함께 넘긴다.
    case form(ScheduleForm)
    case diaries
    /// 일기 쓰기. 처음에 채워 둘 값을 함께 넘긴다.
    case diaryForm(DiaryForm)

    /// 무언가를 쓰고 있는 화면인지
    var isForm: Bool {
        switch self {
        case .form, .diaryForm: true
        case .addHabit, .recommendedHabits, .diaries: false
        }
    }
}
