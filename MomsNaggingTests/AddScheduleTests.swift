import Domain
import Testing
import UIKit
@testable import MomsNagging

@Suite("추가할 때 고르는 것")
struct AddScheduleTests {
    private let christmas = CalendarDay(year: 2026, month: 12, day: 25)!

    @Test("추천 습관은 여섯 분류에 열 개씩 있고 겹치지 않는다")
    func recommendedHabits() {
        #expect(HabitCategory.allCases.map { String(localized: $0.name) } == ["생활", "운동", "성장", "생산성", "식습관", "기타"])
        #expect(HabitCategory.allCases.allSatisfy { $0.habits.count == 10 })
        let names = HabitCategory.allCases.flatMap(\.habits).map { String(localized: $0.name) }
        #expect(Set(names).count == 60)
    }

    @Test("추천 습관은 고른 그대로 습관 이름으로 쓸 수 있다", arguments: HabitCategory.allCases)
    func recommendedHabitFits(category: HabitCategory) {
        for name in category.habits.map({ String(localized: $0.name) }) {
            #expect(ScheduleForm.newHabit(on: christmas, title: name).title.value == name)
        }
    }

    @Test("분류 그림이 실제로 있다", arguments: HabitCategory.allCases)
    func symbolExists(category: HabitCategory) {
        #expect(UIImage(systemName: category.symbol) != nil)
    }

    @Test("수행 시간 보기는 고른 그대로 쓸 수 있다")
    func timingChoiceFits() {
        let choices = TimingView.choices.map { String(localized: $0) }
        #expect(Set(choices).count == 9)
        for choice in choices {
            var timing = ScheduleForm.newTodo(on: christmas).timing
            timing.input = choice
            #expect(timing.value == choice)
        }
    }
}
