import Domain
import SwiftUI

struct OnboardingView: View {
    /// 건너뛰거나 끝까지 봤을 때
    let onFinish: () -> Void

    @State private var page = OnboardingPage.schedule

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $page) {
                ForEach(OnboardingPage.allCases, id: \.self) { page in
                    OnboardingPageView(page: page)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            PageIndicator(count: OnboardingPage.allCases.count, current: page.rawValue)
                .padding(.vertical, 20)

            buttons
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
        }
        .background(.surface)
        .toolbarVisibility(.hidden, for: .navigationBar)
    }

    @ViewBuilder
    private var buttons: some View {
        if let next = page.next {
            HStack {
                Button(action: onFinish) {
                    Text("건너뛰기")
                        .font(.app(.body))
                        .foregroundStyle(.textSecondary)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(.rect)
                }
                Spacer()
                Button("다음") {
                    withAnimation { page = next }
                }
                .buttonStyle(.primary)
            }
        } else {
            Button(action: onFinish) {
                Text("시작해볼래요!")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.primary)
        }
    }
}

private struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        ScrollView {
            VStack(spacing: 44) {
                Text(page.title)
                    .font(.app(.title))
                    .foregroundStyle(.textPrimary)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)

                HStack(spacing: 8) {
                    FaceView(face: .mom(.warm))
                    SpeechBubble {
                        Text(page.message)
                    }
                }

                OnboardingIllustration(page: page)
            }
            .padding(.horizontal, 24)
            .padding(.top, 40)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}

private struct PageIndicator: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == current ? .brandMedium : .outline)
                    .frame(width: index == current ? 32 : 8, height: 8)
            }
        }
        .animation(.default, value: current)
        .accessibilityElement()
        .accessibilityLabel("전체 \(count)쪽 중 \(current + 1)쪽")
    }
}

#Preview {
    OnboardingView {}
}
