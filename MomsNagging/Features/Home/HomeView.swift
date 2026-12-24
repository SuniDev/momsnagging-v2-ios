import Domain
import SwiftUI

struct HomeView: View {
    @Environment(ScheduleStore.self) private var scheduleStore
    @Environment(ProfileStore.self) private var profileStore
    @Environment(TodayClock.self) private var clock
    @Environment(AppNavigation.self) private var navigation
    @AppStorage("hidesReorderGuide") private var hidesReorderGuide = false

    /// 오늘을 보고 있으면 `nil`이다. 자정이 지나면 저절로 새 오늘로 넘어간다.
    @State private var pickedDay: CalendarDay?
    @State private var isMonthOpen = false
    /// 순서를 바꾸는 동안의 목록. 저장해야 실제 순서가 바뀐다.
    @State private var draft: [ScheduleItem]?
    @State private var dialog: HomeDialog?
    @State private var praise: Praise?
    @State private var path: [HomeRoute] = []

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
                        isToday: selectedDay == clock.today
                    )
                } else {
                    list(items)
                }
            }
            .background(.surface)
            .overlay(alignment: .bottomTrailing) {
                VStack(alignment: .trailing, spacing: 12) {
                    if let praise {
                        PraiseToast(praise: praise)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    if !isReordering {
                        AddButton(
                            onAddHabit: { path.append(.addHabit(on: selectedDay)) },
                            onAddTodo: { path.append(.form(.newTodo(on: selectedDay))) }
                        )
                        // 목록 위에 떠 있어서, 너무 커지면 일정을 가린다.
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    }
                }
                .padding(16)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar(canReorder: items.count > 1) }
            .homeDestinations { day in
                if let day { select(day) }
                path = []
            }
        }
        .animation(.snappy, value: praise)
        .sensoryFeedback(.success, trigger: praise) { _, new in new != nil }
        .task(id: praise) {
            guard praise != nil, (try? await Task.sleep(for: .seconds(2.5))) != nil else { return }
            praise = nil
        }
        .homeDialog($dialog, onConfirm: confirm)
        .onChange(of: navigation.homeRequest, initial: true) { openRequestedDay() }
    }

    /// 알림을 눌러 들어왔을 때 그 날짜를 보여준다. (R14)
    private func openRequestedDay() {
        guard let request = navigation.takeHomeRequest() else { return }
        select(request.day ?? clock.today)
        isMonthOpen = false
        draft = nil
        // 쓰고 있던 일정이 있으면 지우지 않고, 나가면 그 날짜가 보인다.
        if !path.contains(where: \.isForm) { path = [] }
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
        // 추가 버튼이 맨 아래 줄의 더보기를 가리지 않게 한다.
        .contentMargins(.bottom, isReordering ? 0 : 88, for: .scrollContent)
        .environment(\.editMode, .constant(isReordering ? .active : .inactive))
        .environment(\.defaultMinListRowHeight, 0)
    }

    private func row(_ item: ScheduleItem) -> some View {
        ScheduleRow(item: item, isReordering: isReordering) {
            toggle(item)
        } menu: {
            ScheduleMenu(
                item: item,
                canCancelPostponement: scheduleStore.schedule.canCancelPostponement(of: item.id),
                onDefer: { askToDefer(item) },
                onCancelDefer: { cancelDefer(item) },
                onEdit: { edit(item) },
                onDelete: { dialog = .delete(item, from: selectedDay) }
            )
        }
    }

    private func toggle(_ item: ScheduleItem) {
        let isCompleting = item.status != .completed
        let isSaved = scheduleStore.update { $0.setCompleted(isCompleting, item.id, on: selectedDay) }
        praise = isSaved && isCompleting ? profileStore.profile.map(Praise.init) : nil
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
            dialog = remaining > 0 ? .skip(item, remaining: remaining) : .cannotSkip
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
        case .skip(let item, _):
            scheduleStore.update { schedule in
                schedule.updateHabit(item.id) { $0.skip(on: selectedDay, today: clock.today) }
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
            Button {
                withAnimation(.snappy) { isMonthOpen.toggle() }
            } label: {
                HStack(spacing: 6) {
                    Text(verbatim: selectedDay.shortText)
                        .font(.app(.title))
                    Image(systemName: "chevron.down")
                        .font(.app(.caption))
                        .rotationEffect(.degrees(isMonthOpen ? 180 : 0))
                        .opacity(isReordering ? 0 : 1)
                }
                .foregroundStyle(.textPrimary)
                .padding(8)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .disabled(isReordering)
            .accessibilityLabel(Text(verbatim: selectedDay.spokenText))
            .accessibilityHint(isMonthOpen ? "월간 달력 접기" : "월간 달력 펼치기")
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
                Button("순서 바꾸기", systemImage: "list.bullet", action: startReordering)
                    .tint(.textPrimary)
                    .disabled(!canReorder)
            }
        }
    }
}

/// 일정이 하나도 없는 날에 보여준다.
private struct EmptyScheduleView: View {
    let personality: MomPersonality
    let isToday: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                SpeechBubble(tail: .bottom) {
                    if isToday {
                        Text("오늘 일정이 없네!\n습관/할일을 추가해 볼까?")
                    } else {
                        Text("일정이 없네!\n습관/할일을 추가해 볼까?")
                    }
                }
                FaceView(face: .mom(personality), size: 96)
            }
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
    }
}

/// 습관이나 할 일을 추가하는 둥근 버튼
private struct AddButton: View {
    @ScaledMetric(relativeTo: .title3) private var size: CGFloat = 56

    let onAddHabit: () -> Void
    let onAddTodo: () -> Void

    var body: some View {
        Menu {
            Button("습관 추가", systemImage: "clock", action: onAddHabit)
            Button("할일 추가", systemImage: "pencil", action: onAddTodo)
        } label: {
            Image(systemName: "plus")
                .font(.app(.title))
                .foregroundStyle(.surface)
                .frame(width: size, height: size)
                .background(.brand, in: .circle)
                .contentShape(.circle)
        }
        .tint(.textPrimary)
        .accessibilityLabel("추가")
    }
}
