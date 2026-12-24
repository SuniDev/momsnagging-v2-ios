import Domain
import SwiftUI

/// 더보기를 눌렀을 때 나오는 메뉴
struct ScheduleMenu: View {
    let item: ScheduleItem
    let canCancelPostponement: Bool
    let onDefer: () -> Void
    let onCancelDefer: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        switch item.kind {
        case .todo: deferButton("미룸")
        case .habit(.timesPerWeek): deferButton("건너뜀")
        case .habit(.weekdays): EmptyView()
        }
        Button("수정", systemImage: "pencil", action: onEdit)
        Button("삭제", systemImage: "trash", role: .destructive, action: onDelete)
    }

    /// 미룸과 건너뜀. 이미 했으면 그 자리에 취소가 나온다. (R3)
    @ViewBuilder
    private func deferButton(_ title: LocalizedStringResource) -> some View {
        switch item.status {
        case .pending:
            Button(title, systemImage: "arrow.right", action: onDefer)
        case .completed:
            Button {} label: {
                Text(title)
                Text("먼저 체크를 풀어 주렴.")
                Image(systemName: "arrow.right")
            }
            .disabled(true)
        case .skipped:
            cancelButton
        case .postponed:
            if canCancelPostponement {
                cancelButton
            } else {
                Button {} label: {
                    Text("취소")
                    Text("다음 날 할 일을 이미 끝냈거나 또 미뤘단다.")
                    Image(systemName: "arrow.uturn.backward")
                }
                .disabled(true)
            }
        }
    }

    private var cancelButton: some View {
        Button("취소", systemImage: "arrow.uturn.backward", action: onCancelDefer)
    }
}
