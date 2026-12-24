import Domain
import SwiftUI

/// 성적표의 통계. 설치한 날부터 오늘까지 센다. (R12)
struct StatisticsView: View {
    @Environment(ScheduleStore.self) private var scheduleStore
    @Environment(ProfileStore.self) private var profileStore
    @Environment(DiaryStore.self) private var diaryStore
    @Environment(TodayClock.self) private var clock

    /// 이번 달을 보고 있으면 `nil`이다.
    @Binding var pickedMonth: Month?

    var body: some View {
        ScrollView {
            if let profile = profileStore.profile {
                let statistics = Statistics(
                    scheduleStore.schedule, installedOn: profile.installedDay, today: clock.today,
                    diaryDays: Array(diaryStore.diaries.keys)
                )
                VStack(spacing: 24) {
                    together(statistics.daysTogether)
                    MonthlyGrades(month: Binding {
                        pickedMonth ?? Month(containing: clock.today)
                    } set: {
                        pickedMonth = $0 == Month(containing: clock.today) ? nil : $0
                    })
                    rows(statistics)
                }
                .padding(24)
            }
        }
    }

    private func together(_ days: Int) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text("엄마와 함께한 지")
                .font(.app(.bodyStrong))
                .foregroundStyle(.textPrimary)
            Text("\(days)일")
                .font(.app(.title))
                .foregroundStyle(.brand)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func rows(_ statistics: Statistics) -> some View {
        VStack(spacing: 0) {
            row("전체 수행", "하루 일정을 모두 해낸 날이란다.", "\(statistics.fullDays)일")
            row("일부 수행", "하루 일정을 1~99% 해낸 날이란다.", "\(statistics.partialDays)일")
            row("습관 수행", "지금까지 습관을 해낸 횟수란다.", "\(statistics.completedHabits)회")
            row("할일 수행", "지금까지 할일을 해낸 횟수란다.", "\(statistics.completedTodos)회")
            row("일기 작성", "지금까지 쓴 일기의 수란다.", "\(statistics.diaries)번")
            row(
                "평균 수행률", "해야 했던 습관과 할일 중에 해낸 비율이란다.",
                statistics.averagePercent.map { "\($0)%" } ?? "-"
            )
        }
    }

    private func row(
        _ title: LocalizedStringResource, _ detail: LocalizedStringResource, _ value: LocalizedStringResource
    ) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.app(.bodyStrong))
                        .foregroundStyle(.textPrimary)
                    Text(detail)
                        .font(.app(.label))
                        .foregroundStyle(.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(value)
                    .font(.app(.title))
                    .foregroundStyle(.brand)
                    .fixedSize()
            }
            .padding(.vertical, 14)
            Divider()
        }
        .accessibilityElement(children: .combine)
    }
}

/// 한 달 동안 받은 주간 평가 등급
private struct MonthlyGrades: View {
    @Environment(GradeStore.self) private var gradeStore

    @Binding var month: Month

    var body: some View {
        VStack(spacing: 8) {
            MonthSwitcher(month: $month)
            HStack(spacing: 0) {
                ForEach(Array(Week.weeks(year: month.year, month: month.month).enumerated()), id: \.element) { index, week in
                    let grade = gradeStore.book.grade(of: week)
                    VStack(spacing: 8) {
                        Text(Self.weekNames[index])
                            .font(.app(.caption))
                            .foregroundStyle(.textSecondary)
                        Text(grade?.name ?? "?")
                            .font(.app(.title))
                            .foregroundStyle(grade == nil ? .textTertiary : .textPrimary)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .combine)
                    .accessibilityValue(grade == nil ? "등급 없음" : "")
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 16)
        .padding(.top, 4)
        .background(.surfaceMuted, in: .rect(cornerRadius: 12))
        .calendarTextSize()
    }

    /// 한 달에는 언제나 네 주나 다섯 주가 있다. (R12)
    private static let weekNames: [LocalizedStringResource] = ["첫째 주", "둘째 주", "셋째 주", "넷째 주", "다섯째 주"]
}
