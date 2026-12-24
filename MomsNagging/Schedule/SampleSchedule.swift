#if DEBUG
import Domain

/// 여러 상태를 한 번에 확인하는 예시. 출시 빌드에는 들어가지 않는다.
extension Schedule {
    mutating func addSamples(today: CalendarDay) {
        let start = today.adding(days: -14)

        func details(_ title: String, _ timing: String, reminder: TimeOfDay? = nil) -> ScheduleDetails {
            ScheduleDetails(title: title, timing: timing, reminder: reminder)
        }

        add(Habit(
            startDay: start,
            details: details("따뜻한 물 한 잔 마시기", "눈 뜨자마자"),
            recurrence: .weekdays(Set(Weekday.allCases))
        ))
        add(Todo(day: today, details: details(
            "택배 온 거 뜯기", "퇴근할 때", reminder: TimeOfDay(hour: 19, minute: 0)
        )))
        // 한 주에 두 번까지 해 두어서, 이번 주에 건너뛸 수 있는 횟수가 남아 있다.
        var stretching = Habit(
            startDay: start, details: details("스트레칭 10분 하기", "자기 전"), recurrence: .timesPerWeek(3)
        )
        for day in (0..<14).map(start.adding(days:)) where day.weekday.rawValue <= 2 {
            stretching.setCompleted(true, on: day)
        }
        add(stretching)
        add(Habit(
            startDay: start,
            details: details("영어 단어 스무 개 외우고 어제 외운 단어도 다시 보기", "지하철에서"),
            recurrence: .timesPerWeek(6)
        ))
        add(Todo(day: today, details: details("세탁소에 겨울 코트 맡기기", "아무 때나")))
        add(Habit(
            startDay: start,
            details: details("이불 정리하기", "눈 뜨자마자"),
            recurrence: .weekdays([.monday, .wednesday, .friday])
        ))
    }

    /// 어제까지 거의 매일 지킨 습관. 셋째 주에만 며칠 빠뜨려서, 여섯 주 가운데 다섯 주가 `수`가 된다.
    mutating func addHistory(from start: CalendarDay, today: CalendarDay) {
        let title = ScheduleDetails(title: "일어나서 물 마시기", timing: "눈 뜨자마자", reminder: nil)
        var habit = Habit(startDay: start, details: title, recurrence: .weekdays(Set(Weekday.allCases)))
        for offset in 0..<start.days(until: today) where !(14...16).contains(offset) {
            habit.setCompleted(true, on: start.adding(days: offset))
        }
        add(habit)
        add(Todo(
            day: today.adding(days: -1), details: ScheduleDetails(title: "빨래 개기", timing: "저녁", reminder: nil)
        ))
    }
}
#endif
