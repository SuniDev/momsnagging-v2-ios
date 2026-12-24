import Domain
import SwiftUI

struct HomeView: View {
    @Environment(ScheduleStore.self) private var scheduleStore
    @Environment(ProfileStore.self) private var profileStore
    @Environment(TodayClock.self) private var clock
    @AppStorage("hidesReorderGuide") private var hidesReorderGuide = false

    /// 오늘을 보고 있으면 `nil`이다. 자정이 지나면 저절로 새 오늘로 넘어간다.
    @State private var pickedDay: CalendarDay?
    @State private var isMonthOpen = false
    /// 순서를 바꾸는 동안의 목록. 저장해야 실제 순서가 바뀐다.
    @State private var draft: [ScheduleItem]?
    @State private var dialog: HomeDialog?
    @State private var praise: Praise?
    @State private var editingItem: ScheduleItem?

    private var selectedDay: CalendarDay { pickedDay ?? clock.today }
    private var isReordering: Bool { draft != nil }

    var body: some View {
        let items = draft ?? scheduleStore.schedule.items(on: selectedDay)

        NavigationStack {
            VStack(spacing: 0) {
                calendar
                Divider()
                if items.isEmpty {
                    EmptyScheduleView(personality: profileStore.profile?.personality ?? .warm)
                } else {
                    list(items)
                }
            }
            .background(.surface)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar(canReorder: items.count > 1) }
            .navigationDestination(item: $editingItem) { _ in
                ComingSoonView(stage: 5)
                    .screenTitle("수정")
            }
        }
        .overlay(alignment: .bottom) {
            if let praise {
                PraiseToast(praise: praise)
                    .padding(16)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.snappy, value: praise)
        .sensoryFeedback(.success, trigger: praise) { _, new in new != nil }
        .task(id: praise) {
            guard praise != nil, (try? await Task.sleep(for: .seconds(2.5))) != nil else { return }
            praise = nil
        }
        .homeDialog($dialog, onConfirm: confirm)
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
                onEdit: { editingItem = item },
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

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                SpeechBubble(tail: .bottom) {
                    Text("오늘 일정이 없네!\n습관/할일을 추가해 볼까?")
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
