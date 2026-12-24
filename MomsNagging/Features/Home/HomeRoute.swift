import Domain
import SwiftUI

/// 홈에서 들어가는 화면
enum HomeRoute: Hashable {
    case addHabit(on: CalendarDay)
    case recommendedHabits(HabitCategory, on: CalendarDay)
    /// 습관 상세나 할 일 상세. 처음에 채워 둘 값을 함께 넘긴다.
    case form(ScheduleForm)

    var isForm: Bool {
        if case .form = self { true } else { false }
    }
}

extension View {
    /// - Parameter onSave: 습관 상세나 할 일 상세에서 저장했을 때 부른다.
    func homeDestinations(onSave: @escaping (CalendarDay?) -> Void) -> some View {
        navigationDestination(for: HomeRoute.self) { route in
            switch route {
            case .addHabit(let day): AddHabitView(day: day)
            case .recommendedHabits(let category, let day): RecommendedHabitsView(category: category, day: day)
            case .form(let initial): ScheduleFormView(initial: initial, onSave: onSave)
            }
        }
    }
}
