import Domain
import SwiftUI

/// 일정이 하나도 없는 날에 보여준다.
struct EmptyScheduleView: View {
    let personality: MomPersonality
    let isToday: Bool
    /// 습관을 한 번도 추가하지 않은 사람인지
    let isFirst: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                SpeechBubble(tail: .bottom) {
                    if isFirst {
                        Text("아래 + 버튼을 눌러서\n습관을 하나 만들어 볼까?")
                    } else if isToday {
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
