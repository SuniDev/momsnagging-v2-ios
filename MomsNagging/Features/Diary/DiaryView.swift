import Domain
import SwiftUI

/// 일기장. 달력에서 날짜를 고르면 그날 일기를 보여준다.
struct DiaryView: View {
    @Environment(DiaryStore.self) private var diaryStore
    @Environment(ProfileStore.self) private var profileStore
    @Environment(TodayClock.self) private var clock

    @Binding var selectedDay: CalendarDay
    /// 일기를 저장하고 돌아왔을 때 엄마가 하는 말
    let word: MomWord?

    @State private var isAskingToDelete = false

    var body: some View {
        let diary = diaryStore.diaries[selectedDay]
        let formRoute = HomeRoute.diaryForm(DiaryForm(day: selectedDay, editing: diary))

        ScrollView {
            VStack(spacing: 0) {
                MonthCalendar(showing: selectedDay) { day in
                    DayButton(
                        day: day, isSelected: day == selectedDay, isToday: day == clock.today, showsWeekday: false,
                        hasDiary: diaryStore.diaries[day] != nil
                    ) { selectedDay = day }
                }
                Divider()
                VStack(alignment: .leading, spacing: 12) {
                    heading(canDelete: diary != nil)
                    NavigationLink(value: formRoute) {
                        if let diary {
                            page(diary)
                        } else {
                            emptyPage
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(diary == nil ? "일기 쓰기" : "일기 수정")
                }
                .padding(24)
            }
        }
        .background(.surface)
        .overlay(alignment: .bottom) {
            if let word {
                MomToast(word: word).padding(16)
            }
        }
        .screenTitle("일기장")
        .toolbarVisibility(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                NavigationLink(value: formRoute) {
                    Label(diary == nil ? "일기 쓰기" : "일기 수정", image: .iconDiaryWrite)
                }
                .tint(.textPrimary)
            }
        }
        .alert("일기를 삭제하면 되돌릴 수 없단다.\n그래도 삭제하겠니?", isPresented: $isAskingToDelete) {
            Button("아니요", role: .cancel) {}
            Button("삭제", role: .destructive) { diaryStore.delete(on: selectedDay) }
        }
    }

    private func heading(canDelete: Bool) -> some View {
        HStack {
            Group {
                if selectedDay == clock.today {
                    Text("오늘의 일기")
                } else {
                    Text(verbatim: selectedDay.fullText)
                        .accessibilityLabel(Text(verbatim: selectedDay.spokenText))
                }
            }
            .font(.app(.bodyStrong))
            .foregroundStyle(.textPrimary)
            .accessibilityAddTraits(.isHeader)
            Spacer()
            if canDelete {
                Button("일기 삭제", image: .iconDelete) { isAskingToDelete = true }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.plain)
                    .foregroundStyle(.textSecondary)
                    .frame(width: 44, height: 44)
                    .contentShape(.rect)
            }
        }
        .frame(minHeight: 44)
    }

    private func page(_ diary: Diary) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(verbatim: diary.title)
                .font(.app(.bodyStrong))
            Text(verbatim: diary.content)
                .font(.app(.body))
                .lineSpacing(6)
        }
        .foregroundStyle(.textPrimary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.surfaceMuted, in: .rect(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }

    private var emptyPage: some View {
        VStack(spacing: 12) {
            FaceView(face: .mom(profileStore.profile?.personality ?? .warm), size: 56)
                .opacity(0.5)
            Text("해당 날짜에 일기가 없단다.")
                .font(.app(.body))
                .foregroundStyle(.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .background(.surfaceMuted, in: .rect(cornerRadius: 12))
    }
}
