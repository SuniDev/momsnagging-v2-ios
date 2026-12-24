import Foundation
import Testing
@testable import Domain

/// 2026년 12월 21일(월)부터 27일(일)까지. 테스트는 이 주를 "이번 주"로 쓴다.
let thisWeek = Week(containing: CalendarDay(year: 2026, month: 12, day: 21)!)

let everyDay = Set(Weekday.allCases)

extension Week {
    subscript(_ weekday: Weekday) -> CalendarDay {
        days[weekday.rawValue - 1]
    }
}

extension ScheduleDetails {
    static let sample = ScheduleDetails(title: "물 마시기", timing: "아무때나", reminder: nil)
}

extension Habit {
    /// 이번 주 월요일보다 훨씬 전에 시작한 습관
    static func ongoing(_ recurrence: Recurrence, completed: Set<Weekday> = []) -> Habit {
        starting(CalendarDay(year: 2026, month: 1, day: 5)!, recurrence, completed: completed)
    }

    static func starting(
        _ day: CalendarDay,
        _ recurrence: Recurrence,
        completed: Set<Weekday> = []
    ) -> Habit {
        var habit = Habit(startDay: day, details: .sample, recurrence: recurrence)
        for weekday in completed {
            habit.setCompleted(true, on: thisWeek[weekday])
        }
        return habit
    }
}

extension Schedule {
    /// 월요일부터 일요일까지 하루 수행률(%). 해야 했던 일정이 없는 날은 `nil`이다.
    func percents(in week: Week = thisWeek) -> [Int?] {
        week.days.map { day in progress(on: day).map { Int(($0.rate * 100).rounded()) } }
    }

    mutating func requirePostpone(_ id: Todo.ID) throws -> Todo.ID {
        let next = postponeTodo(id)
        return try #require(next)
    }
}
