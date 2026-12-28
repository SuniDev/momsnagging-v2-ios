import Domain
import StoreKit
import SwiftUI

struct HomeView: View {
    @Environment(ScheduleStore.self) private var scheduleStore
    @Environment(ProfileStore.self) private var profileStore
    @Environment(TodayClock.self) private var clock
    @Environment(AppNavigation.self) private var navigation
    @Environment(\.requestReview) private var requestReview
    @AppStorage(AppSetting.hidesReorderGuide.rawValue) private var hidesReorderGuide = false
    @AppStorage(AppSetting.guideStep.rawValue) private var guideStep = GuideStep.adding
    @AppStorage(AppSetting.hasAskedForReview.rawValue) private var hasAskedForReview = false

    /// 오늘을 보고 있으면 `nil`이다. 자정이 지나면 저절로 새 오늘로 넘어간다.
    @State private var pickedDay: CalendarDay?
    @State private var isMonthOpen = false
    /// 순서를 바꾸는 동안의 목록. 저장해야 실제 순서가 바뀐다.
    @State private var draft: [ScheduleItem]?
    @State private var dialog: HomeDialog?
    @State private var word: MomWord?
    /// 목록 위에 떠 있는 안내 말풍선의 높이
    @State private var guideHeight: CGFloat = 0
    @State private var path: [HomeRoute] = []
    /// 일기장에서 고른 날짜. 오늘이면 `nil`이다.
    @State private var diaryDay: CalendarDay?

    private var selectedDay: CalendarDay { pickedDay ?? clock.today }
    private var isReordering: Bool { draft != nil }

    var body: some View {
        let items = draft ?? scheduleStore.schedule.items(on: selectedDay)

        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                calendar
                Divider()
                if items.isEmpty {
                    EmptyScheduleView(
                        personality: profileStore.profile?.personality ?? .warm,
                        isToday: selectedDay == clock.today,
                        isFirst: guideStep == .adding
                    )
                } else {
                    list(items)
                }
            }
            .background(.surface)
            .overlay(alignment: .bottomTrailing) {
                VStack(alignment: .trailing, spacing: Self.guideSpacing) {
                    // 일기장에 들어가 있을 때는 일기장이 보여준다.
                    if let word, path.isEmpty {
                        MomToast(word: word)
                    } else if !isReordering, !items.isEmpty {
                        guide
                            .onGeometryChange(for: CGFloat.self, of: \.size.height) { guideHeight = $0 }
                    }
                    if !isReordering {
                        AddButton(
                            onAddHabit: { path.append(.addHabit(on: selectedDay)) },
                            onAddTodo: { path.append(.form(.newTodo(on: selectedDay))) }
                        )
                    }
                }
                .padding(16)
                // 목록 위에 떠 있어서, 너무 커지면 일정을 가리거나 화면을 넘친다.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar(canReorder: items.count > 1) }
            .navigationDestination(for: HomeRoute.self, destination: destination)
        }
        .momWordTiming($word)
        .onChange(of: path.isEmpty) { word = nil }
        .homeDialog($dialog, onConfirm: confirm)
        .onChange(of: dialog != nil) {
            // 더보기를 써 봤으면 안내를 마친다.
            if guideStep == .more { guideStep = .finished }
        }
        .onChange(of: navigation.homeRequest, initial: true) { openRequestedDay() }
        .onChange(of: clock.today) { old, today in
            pickedDay = pickedDay.afterTodayChanged(from: old, to: today)
            diaryDay = diaryDay.afterTodayChanged(from: old, to: today)
        }
    }

    /// 알림을 눌러 들어왔을 때 그 날짜를 보여준다. (R14)
    private func openRequestedDay() {
        guard let request = navigation.takeHomeRequest() else { return }
        select(request.day ?? clock.today)
        isMonthOpen = false
        draft = nil
        dialog = nil
        // 쓰고 있던 일정이나 일기가 있으면 지우지 않고, 나가면 그 날짜가 보인다.
        if !path.contains(where: \.isForm) { path = [] }
    }

    // MARK: - 들어가는 화면

    @ViewBuilder
    private func destination(_ route: HomeRoute) -> some View {
        switch route {
        case .addHabit(let day):
            AddHabitView(day: day)
        case .recommendedHabits(let category, let day):
            RecommendedHabitsView(category: category, day: day)
        case .form(let initial):
            ScheduleFormView(initial: initial) { day in
                if let day { select(day) }
                path = []
                if guideStep == .adding { guideStep = .completing }
            }
        case .diaries:
            DiaryView(
                selectedDay: Binding { diaryDay ?? clock.today } set: { diaryDay = $0 == clock.today ? nil : $0 },
                word: word
            )
        case .diaryForm(let initial):
            DiaryFormView(initial: initial) { diary in
                diaryDay = diary.day == clock.today ? nil : diary.day
                path = [.diaries]
                word = profileStore.profile.map(MomWord.diaryThanks)
            }
        }
    }

    private func openDiaries() {
        diaryDay = pickedDay
        path.append(.diaries)
    }

    // MARK: - 달력

    @ViewBuilder
    private var calendar: some View {
        if isMonthOpen {
            MonthCalendar(selectedDay: selectedDay, today: clock.today) { day in
                select(day)
                withAnimation(.snappy) { isMonthOpen = false }
            }
            .transition(.opacity)
        } else {
            WeekCalendar(selectedDay: selectedDay, today: clock.today, onSelect: select)
                .disabled(isReordering)
                .opacity(isReordering ? 0.4 : 1)
                .transition(.opacity)
        }
    }

    private func select(_ day: CalendarDay) {
        pickedDay = day == clock.today ? nil : day
    }

    // MARK: - 목록

    private func list(_ items: [ScheduleItem]) -> some View {
        List {
            ForEach(items) { item in
                row(item)
            }
            .onMove(perform: isReordering ? { draft?.move(fromOffsets: $0, toOffset: $1) } : nil)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .contentMargins(.bottom, isReordering ? 0 : floatingHeight, for: .scrollContent)
        .environment(\.editMode, .constant(isReordering ? .active : .inactive))
        .environment(\.defaultMinListRowHeight, 0)
    }

    /// 목록을 끝까지 내렸을 때, 떠 있는 추가 버튼과 안내 말풍선이 맨 아래 줄을 가리지 않을 만큼의 높이.
    /// 칭찬은 잠깐 떴다 사라져서 넣지 않는다.
    private var floatingHeight: CGFloat {
        let addButton: CGFloat = 88
        return switch guideStep {
        case .completing, .more: addButton + guideHeight + Self.guideSpacing
        case .adding, .finished: addButton
        }
    }

    private static let guideSpacing: CGFloat = 12

    private func row(_ item: ScheduleItem) -> some View {
        ScheduleRow(item: item, isReadOnly: isReordering) {
            toggle(item)
        } menu: {
            ScheduleMenu(
                item: item,
                canCancelPostponement: scheduleStore.schedule.canCancelPostponement(of: item.id),
                onDefer: { askToDefer(item) },
                onCancelDefer: { askToCancelDefer(item) },
                onEdit: { edit(item) },
                onDelete: { dialog = .delete(item, from: selectedDay) }
            )
        }
    }

    private func toggle(_ item: ScheduleItem) {
        let isCompleting = item.status != .completed
        let isSaved = scheduleStore.update { $0.setCompleted(isCompleting, item.id, on: selectedDay) }
        guard isSaved, isCompleting, let profile = profileStore.profile else {
            word = nil
            return
        }
        word = .praise(profile)
        withAnimation(.snappy) {
            switch guideStep {
            case .completing: guideStep = .more
            case .more: guideStep = .finished
            case .adding, .finished: break
            }
        }
        if !hasAskedForReview, profile.canAskForReview(on: clock.today) { askForReview() }
    }

    /// 하던 일을 끊지 않게, 칭찬이 사라진 뒤에 부탁한다.
    private func askForReview() {
        hasAskedForReview = true
        Task {
            try? await Task.sleep(for: .seconds(3))
            requestReview()
        }
    }

    // MARK: - 처음 안내

    @ViewBuilder
    private var guide: some View {
        switch guideStep {
        case .completing:
            GuideBubble(message: "해냈으면 왼쪽 네모를 눌러 보렴. 완료로 바뀐단다.")
        case .more:
            GuideBubble(message: """
                오른쪽 점 세 개를 누르면 고치거나 지울 수 있단다. \
                할일은 내일로 미룰 수 있고, 일주일에 몇 번 하는 습관은 건너뛸 수도 있어.
                """)
        // 처음 안내는 빈 화면의 엄마가 한다.
        case .adding, .finished:
            EmptyView()
        }
    }

    // MARK: - 더보기

    private func edit(_ item: ScheduleItem) {
        let form = ScheduleForm(
            editing: item.id, in: scheduleStore.schedule, on: selectedDay, today: clock.today
        )
        if let form { path.append(.form(form)) }
    }

    private func askToDefer(_ item: ScheduleItem) {
        if item.kind == .todo {
            dialog = .postpone(item, isToday: selectedDay == clock.today)
        } else {
            let remaining = scheduleStore.schedule.habit(item.id)?
                .remainingSkips(on: selectedDay, today: clock.today) ?? 0
            dialog = remaining > 0 ? .skip(item, on: selectedDay, remaining: remaining) : .cannotSkip
        }
    }

    private func askToCancelDefer(_ item: ScheduleItem) {
        if let todo = scheduleStore.schedule.editedTodoRemoved(byCancelling: item.id) {
            dialog = .cancelPostponement(item, removing: todo)
        } else {
            cancelDefer(item)
        }
    }

    private func cancelDefer(_ item: ScheduleItem) {
        scheduleStore.update { schedule in
            switch item.kind {
            case .todo: schedule.cancelPostponement(of: item.id)
            case .habit: schedule.updateHabit(item.id) { $0.cancelSkip(on: selectedDay) }
            }
        }
    }

    private func confirm(_ dialog: HomeDialog) {
        switch dialog {
        case .postpone(let item, _):
            scheduleStore.update { $0.postponeTodo(item.id) != nil }
        case .cancelPostponement(let item, _):
            cancelDefer(item)
        case .skip(let item, let day, _):
            scheduleStore.update { schedule in
                schedule.updateHabit(item.id) { $0.skip(on: day, today: clock.today) }
            }
        case .delete(let item, let day):
            withAnimation {
                _ = scheduleStore.update {
                    $0.delete(item.id, from: day)
                    return true
                }
            }
        case .reorderGuide:
            hidesReorderGuide = true
        case .cannotSkip:
            break
        }
    }

    // MARK: - 순서 바꾸기

    private func startReordering() {
        withAnimation(.snappy) {
            isMonthOpen = false
            draft = scheduleStore.schedule.items(on: selectedDay)
        }
        if !hidesReorderGuide { dialog = .reorderGuide }
    }

    private func saveOrder() {
        guard let draft, scheduleStore.update({ $0.reorder(draft.map(\.id)) }) else { return }
        withAnimation(.snappy) { self.draft = nil }
    }

    // MARK: - 위쪽 버튼

    @ToolbarContentBuilder
    private func toolbar(canReorder: Bool) -> some ToolbarContent {
        ToolbarItem(placement: .principal) {
            DayTitleButton(day: selectedDay, isOpen: isMonthOpen, showsArrow: !isReordering) {
                withAnimation(.snappy) { isMonthOpen.toggle() }
            }
            .disabled(isReordering)
        }
        if isReordering {
            ToolbarItem(placement: .cancellationAction) {
                Button("취소") { withAnimation(.snappy) { draft = nil } }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("저장", action: saveOrder)
            }
        } else {
            ToolbarItem(placement: .topBarLeading) {
                Button("순서 바꾸기", image: .iconList, action: startReordering)
                    .tint(.textPrimary)
                    .disabled(!canReorder)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("일기장", image: .iconDiary, action: openDiaries)
                    .tint(.textPrimary)
            }
        }
    }
}
