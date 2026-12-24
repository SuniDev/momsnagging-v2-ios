import Domain
import SwiftUI

/// 일기 쓰기. 새로 쓸 때와 수정할 때 모두 쓴다.
struct DiaryFormView: View {
    @Environment(DiaryStore.self) private var diaryStore
    @Environment(ProfileStore.self) private var profileStore
    @Environment(TodayClock.self) private var clock

    let onSave: (Diary) -> Void

    @State private var initial: DiaryForm
    @State private var form: DiaryForm
    @State private var isCalendarOpen = false
    /// 쓰던 일기를 두고 옮겨 가도 되는지 묻고 있는 날짜
    @State private var dayToOpen: CalendarDay?
    @State private var isSaved = false
    @FocusState private var isTypingTitle: Bool
    @FocusState private var isTypingContent: Bool

    init(initial: DiaryForm, onSave: @escaping (Diary) -> Void) {
        self.onSave = onSave
        _initial = State(initialValue: initial)
        _form = State(initialValue: initial)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                if isCalendarOpen {
                    calendar
                    Divider()
                }
                VStack(spacing: 24) {
                    FormField("제목", isRequired: true) {
                        TextCount(text: form.title)
                    } content: {
                        LimitedTextField(
                            placeholder: "일기 제목을 써 보렴.", text: $form.title, isFocused: $isTypingTitle,
                            onNext: { isTypingContent = true }
                        )
                    }
                    FormField("내용", isRequired: true) {
                        TextCount(text: form.content)
                    } content: {
                        LimitedTextField(
                            placeholder: (profileStore.profile?.personality ?? .warm).diaryQuestion,
                            text: $form.content, isFocused: $isTypingContent, minLines: 10
                        )
                    }
                }
                .padding(24)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .background(.surface)
        .navigationTitle("일기 쓰기")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .principal) {
                DayTitleButton(day: form.day, isOpen: isCalendarOpen) {
                    setCalendarOpen(!isCalendarOpen)
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("완료", action: save)
                    .disabled(isSaved || form.diary(replacing: initial) == nil)
            }
        }
        .confirmsLeaving(
            when: !isSaved && form.hasChanges(from: initial),
            message: "지금 나가면 일기가 저장되지 않는단다.\n그래도 나가겠니?"
        )
        .alert(
            "날짜를 바꾸면 쓰던 일기가 저장되지 않는단다.\n그래도 바꾸겠니?",
            isPresented: Binding { dayToOpen != nil } set: { if !$0 { dayToOpen = nil } },
            presenting: dayToOpen
        ) { day in
            Button("아니요", role: .cancel) {}
            Button("네", role: .destructive) { open(day) }
        }
    }

    private var calendar: some View {
        MonthCalendar(showing: form.day) { day in
            DayButton(
                day: day, isSelected: day == form.day, isToday: day == clock.today, showsWeekday: false,
                hasDiary: diaryStore.diaries[day] != nil
            ) {
                if day == form.day {
                    setCalendarOpen(false)
                } else if form.hasChanges(from: initial) {
                    dayToOpen = day
                } else {
                    open(day)
                }
            }
        }
        .transition(.opacity)
    }

    private func setCalendarOpen(_ isOpen: Bool) {
        isTypingTitle = false
        isTypingContent = false
        withAnimation(.snappy) { isCalendarOpen = isOpen }
    }

    /// 그 날짜에 쓴 일기가 있으면 불러온다.
    private func open(_ day: CalendarDay) {
        initial = DiaryForm(day: day, editing: diaryStore.diaries[day])
        form = initial
        setCalendarOpen(false)
    }

    private func save() {
        guard let diary = form.diary(replacing: initial), diaryStore.save(diary) else { return }
        isSaved = true
        onSave(diary)
    }
}
