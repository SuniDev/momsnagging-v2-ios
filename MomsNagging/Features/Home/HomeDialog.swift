import Domain
import SwiftUI

/// 홈에서 묻거나 알려주는 창
enum HomeDialog {
    case postpone(ScheduleItem, isToday: Bool)
    /// `removing`은 미룸을 취소하면 함께 지워질 할 일
    case cancelPostponement(ScheduleItem, removing: Todo)
    /// `remaining`은 이번 주에 앞으로 더 건너뛸 수 있는 횟수
    case skip(ScheduleItem, on: CalendarDay, remaining: Int)
    case cannotSkip
    case delete(ScheduleItem, from: CalendarDay)
    case reorderGuide

    fileprivate var title: LocalizedStringResource {
        switch self {
        case .postpone(_, isToday: true): "오늘 하루 많이 바빴구나."
        case .postpone(_, isToday: false): "많이 바빴구나."
        case .cancelPostponement: "미룸을 취소할 거니?"
        case .skip(_, _, let remaining): "이번 주에 \(remaining)번 더 건너뛸 수 있단다."
        case .cannotSkip: "해당 습관은 더 이상 건너뛸 수 없단다!"
        case .delete: "정말로 삭제할 거니?"
        case .reorderGuide: "순서 바꾸기"
        }
    }

    fileprivate var message: LocalizedStringResource? {
        switch self {
        case .postpone(let item, isToday: true):
            item.details.reminder == nil ? "내일 다시 해 볼까?" : "내일 같은 시각에 다시 알려 줄까?"
        case .postpone(let item, isToday: false):
            item.details.reminder == nil ? "다음 날 다시 해 볼까?" : "다음 날 같은 시각에 다시 알려 줄까?"
        case .cancelPostponement(_, let todo):
            "\(todo.day.monthAndDay) 할일 ‘\(todo.details.title)’도 함께 지워진단다."
        case .skip: "이번 한 번은 건너뛸까?"
        case .cannotSkip: nil
        case .delete(let item, let day):
            item.kind == .todo ? nil : "\(day.monthAndDay)부터 보이지 않고, 그 전 기록은 남는단다."
        case .reorderGuide: "오른쪽 손잡이를 잡고 위아래로 끌면 순서를 바꿀 수 있단다."
        }
    }
}

extension View {
    /// - Parameter onConfirm: `네`, `삭제`, `다시 보지 않기`를 눌렀을 때 부른다.
    func homeDialog(_ dialog: Binding<HomeDialog?>, onConfirm: @escaping (HomeDialog) -> Void) -> some View {
        alert(
            dialog.wrappedValue.map { Text($0.title) } ?? Text(verbatim: ""),
            isPresented: Binding { dialog.wrappedValue != nil } set: { if !$0 { dialog.wrappedValue = nil } },
            presenting: dialog.wrappedValue
        ) { dialog in
            switch dialog {
            case .postpone, .skip:
                Button("아니요", role: .cancel) {}
                Button("네") { onConfirm(dialog) }
            case .cancelPostponement:
                Button("아니요", role: .cancel) {}
                Button("네", role: .destructive) { onConfirm(dialog) }
            case .delete:
                Button("아니요", role: .cancel) {}
                Button("삭제", role: .destructive) { onConfirm(dialog) }
            case .reorderGuide:
                Button("다시 보지 않기") { onConfirm(dialog) }
                Button("닫기", role: .cancel) {}
            case .cannotSkip:
                Button("닫기", role: .cancel) {}
            }
        } message: { dialog in
            if let message = dialog.message { Text(message) }
        }
    }
}
