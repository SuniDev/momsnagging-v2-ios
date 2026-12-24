import Domain
import SwiftUI

/// 처음 쓰는 사람에게 습관을 추가하고 완료하는 순서를 알려주는 차례
///
/// 다른 화면을 흉내 내지 않고, 실제로 쓰는 화면마다 그때 할 일을 말해 준다.
enum GuideStep: Int {
    /// 홈의 + 버튼부터 저장할 때까지
    case adding
    /// 목록에서 처음 완료할 때까지
    case completing
    /// 더보기 버튼 알려주기
    case more
    case finished
}

/// 엄마가 하는 안내 한마디. 닫으면 남은 안내도 모두 보여주지 않는다.
struct GuideBubble: View {
    @Environment(ProfileStore.self) private var profileStore
    @AppStorage(AppSetting.guideStep.rawValue) private var step = GuideStep.adding

    let message: LocalizedStringResource

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            FaceView(face: .mom(profileStore.profile?.personality ?? .warm), size: 44)
            SpeechBubble {
                HStack(alignment: .top, spacing: 4) {
                    Text(message)
                        .font(.app(.body))
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Button("안내 닫기", systemImage: "xmark") {
                        withAnimation(.snappy) { step = .finished }
                    }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.plain)
                    .font(.app(.label))
                    .foregroundStyle(.textSecondary)
                    .frame(width: 44, height: 44)
                    .contentShape(.rect)
                    .padding(EdgeInsets(top: -10, leading: 0, bottom: -10, trailing: -14))
                }
            }
        }
        .transition(.opacity)
    }
}
