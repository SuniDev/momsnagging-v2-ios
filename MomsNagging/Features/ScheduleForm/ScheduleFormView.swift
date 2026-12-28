import Domain
import SwiftUI

/// 습관 상세와 할 일 상세. 새로 만들 때와 수정할 때 모두 쓴다.
struct ScheduleFormView: View {
    /// 펼치면 길어져서 화면을 옮겨 보여줘야 하는 곳
    private enum Expandable: Hashable {
        case day
        case reminder
    }

    @Environment(ScheduleStore.self) private var scheduleStore
    @Environment(ProfileStore.self) private var profileStore
    @Environment(TodayClock.self) private var clock
    @Environment(\.notificationPermission) private var notificationPermission
    @Environment(\.scenePhase) private var scenePhase

    let initial: ScheduleForm
    /// 홈에서 보여줄 날짜를 함께 알려준다. 보고 있던 날짜 그대로면 `nil`이다.
    let onSave: (CalendarDay?) -> Void

    @State private var form: ScheduleForm
    @State private var isTimingPresented = false
    @State private var isCalendarOpen = false
    @State private var isSaved = false
    /// 알림을 끄기 전에 고른 시각. 다시 켜면 돌려놓는다.
    @State private var lastReminder: TimeOfDay?
    /// 기기 설정에서 알림을 막아 뒀는지
    @State private var isDenied = false
    @FocusState private var isTyping: Bool
    @AppStorage(AppSetting.guideStep.rawValue) private var guideStep = GuideStep.adding

    init(initial: ScheduleForm, onSave: @escaping (CalendarDay?) -> Void) {
        self.initial = initial
        self.onSave = onSave
        _form = State(initialValue: initial)
    }

    private var isHabit: Bool { form.isHabit }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(spacing: 24) {
                    if guideStep == .adding {
                        GuideBubble(message: "빨간 별이 있는 칸을 채우고 완료를 누르면 홈 목록에 추가된단다.")
                    }
                    if let day = form.changesFrom {
                        note("\(day.monthAndDay)부터 바뀌고, 그 전 기록은 남는단다.")
                    }
                    titleField
                    Divider()
                    timingField
                    Divider()
                    dayField(scroll)
                        .id(Expandable.day)
                    Divider()
                    if isHabit {
                        FormField("이행 주기", isRequired: true) {
                            RecurrencePicker(form: $form)
                        }
                        Divider()
                    }
                    reminderField(scroll)
                }
                .padding(24)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .background(.surface)
        .screenTitle(isHabit ? "습관 상세" : "할일 상세")
        .toolbarVisibility(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("완료", action: save)
                    .disabled(isSaved || !form.canSave(replacing: initial))
            }
        }
        .confirmsLeaving(
            when: !isSaved && form.hasChanges(from: initial),
            message: isHabit
                ? "지금 나가면 습관이 저장되지 않는단다.\n그래도 나가겠니?"
                : "지금 나가면 할일이 저장되지 않는단다.\n그래도 나가겠니?"
        )
        .navigationDestination(isPresented: $isTimingPresented) {
            TimingView(timing: form.timing) { form.timing = $0 }
        }
        // 설정 앱에서 바꾸고 돌아왔을 때도 다시 본다.
        .task(id: scenePhase) { isDenied = await notificationPermission.isDenied() }
    }

    private func save() {
        guard scheduleStore.update({ $0.save(form) }) else { return }
        isSaved = true
        onSave(form.dayToShow(replacing: initial))
    }

    // MARK: - 항목

    private var titleField: some View {
        FormField(isHabit ? "습관 이름" : "할일 이름", isRequired: true) {
            TextCount(text: form.title)
        } content: {
            LimitedTextField(
                placeholder: isHabit ? "어떤 습관 추가할래?" : "어떤 할일 추가할래?",
                text: $form.title,
                isFocused: $isTyping
            )
        }
    }

    private var timingField: some View {
        FormField("수행 시간", isRequired: true) {
            ChoiceField(
                title: "수행 시간", value: form.timing.value, placeholder: "어떤 시간 혹은 상황에서 할래?"
            ) {
                isTyping = false
                isTimingPresented = true
            }
        }
    }

    private func dayField(_ scroll: ScrollViewProxy) -> some View {
        let title: LocalizedStringResource = isHabit ? "시작 날짜" : "날짜"
        return FormField(title, isRequired: true) {
            ChoiceField(
                title: title,
                value: form.day.fullText,
                spokenValue: form.day.spokenText,
                action: form.canChangeDay ? { setCalendarOpen(!isCalendarOpen, scroll) } : nil
            )

            if !form.canChangeDay {
                note("이미 시작한 습관은 시작 날짜를 바꿀 수 없단다.")
            }
            if isCalendarOpen {
                MonthCalendar(selectedDay: form.day, today: clock.today) { day in
                    form.day = day
                    setCalendarOpen(false, scroll)
                }
                .transition(.opacity)
            }
        }
    }

    /// 미리 알아 두면 좋은 한 줄
    private func note(_ text: LocalizedStringResource) -> some View {
        Text(text)
            .font(.app(.label))
            .foregroundStyle(.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func setCalendarOpen(_ isOpen: Bool, _ scroll: ScrollViewProxy) {
        isTyping = false
        withAnimation(.snappy) {
            isCalendarOpen = isOpen
        } completion: {
            if isOpen { reveal(.day, in: scroll, anchor: .top) }
        }
    }

    private func reminderField(_ scroll: ScrollViewProxy) -> some View {
        VStack(spacing: 8) {
            Toggle(isOn: hasReminder(scroll)) {
                Text("잔소리 알림")
                    .font(.app(.bodyStrong))
                    .foregroundStyle(.textPrimary)
            }
            .tint(.brand)

            blockedNotice

            if let reminder = form.reminder {
                // 알림을 끄면 닫히는 동안에도 값을 읽고, 돌던 휠이 멈추며 값을 쓴다.
                // 값이 없을 때 읽으면 앱이 멈추는 `Binding($form.reminder)`를 쓰지 않는다.
                VStack(spacing: 8) {
                    ReminderPicker(time: Binding {
                        form.reminder ?? reminder
                    } set: {
                        if form.reminder != nil { form.reminder = $0 }
                    })
                        .frame(maxWidth: .infinity)
                    // 휠 위에 두면 안내가 생길 때마다 휠이 밀려난다.
                    missedNotice
                }
                .id(Expandable.reminder)
                .transition(.opacity)
            }
        }
        .onChange(of: missedReminder) {
            if missedReminder != nil { reveal(.reminder, in: scroll, anchor: .bottom) }
        }
    }

    /// 고른 시각이 이미 지났는지. 알림이 막혀 있으면 그것부터 알려준다. (R15)
    private var missedReminder: MissedReminder? {
        guard blockedNagging == nil else { return nil }
        let now = TimeOfDay(.now, in: .autoupdatingCurrent)
        return form.missedReminder(replacing: initial, today: clock.today, time: now)
    }

    @ViewBuilder
    private var missedNotice: some View {
        switch missedReminder {
        case .always: note("이미 지난 시각이라 엄마가 잔소리를 못 한단다.")
        case .today: note("오늘은 이미 지난 시각이라 다음번부터 잔소리할게.")
        case nil: EmptyView()
        }
    }

    private var blockedNagging: BlockedNagging? {
        BlockedNagging(form, settings: profileStore.profile?.naggingSettings ?? NaggingSettings(), isDenied: isDenied)
    }

    /// 켠 알림이 막혀 있을 때 까닭을 알려준다. (R13)
    @ViewBuilder
    private var blockedNotice: some View {
        switch blockedNagging {
        case .byDevice:
            DeniedNaggingNotice()
        case .bySettings:
            BlockedNaggingNotice(
                message: isHabit
                    ? "알림 설정에서 습관 알림을 꺼 둬서 엄마가 잔소리를 못 한단다."
                    : "알림 설정에서 할일 알림을 꺼 둬서 엄마가 잔소리를 못 한단다.",
                actionTitle: isHabit ? "습관 알림 켜기" : "할일 알림 켜기"
            ) {
                withAnimation(.snappy) {
                    profileStore.update {
                        if isHabit { $0.naggingSettings.habits = true } else { $0.naggingSettings.todos = true }
                    }
                }
            }
        case nil:
            EmptyView()
        }
    }

    private func hasReminder(_ scroll: ScrollViewProxy) -> Binding<Bool> {
        Binding {
            form.reminder != nil
        } set: { isOn in
            isTyping = false
            withAnimation(.snappy) {
                if !isOn { lastReminder = form.reminder }
                form.reminder = isOn ? lastReminder ?? TimeOfDay(.now, in: .autoupdatingCurrent).nextReminder : nil
            } completion: {
                if isOn { reveal(.reminder, in: scroll, anchor: .bottom) }
            }
        }
    }

    /// 펼친 곳이 가려지지 않게 화면을 옮긴다. 다 펼쳐진 뒤에 불러야 끝까지 옮겨진다.
    private func reveal(_ target: Expandable, in scroll: ScrollViewProxy, anchor: UnitPoint) {
        withAnimation(.snappy) { scroll.scrollTo(target, anchor: anchor) }
    }
}
