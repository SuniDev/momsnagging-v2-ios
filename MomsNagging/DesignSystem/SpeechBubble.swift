import SwiftUI

/// 노란 테두리 말풍선. 꼬리는 말하는 사람 쪽을 향한다.
struct SpeechBubble<Content: View>: View {
    var tail: Edge = .leading
    @ViewBuilder let content: Content

    var body: some View {
        content
            .font(.app(.bodyStrong))
            .foregroundStyle(.textPrimary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .padding(Edge.Set(tail), BubbleShape.tailLength)
            .background {
                BubbleShape(tail: tail)
                    .fill(.surface)
                    .stroke(.highlight, lineWidth: 2)
            }
    }
}

nonisolated private struct BubbleShape: Shape {
    static let tailLength: CGFloat = 12

    let tail: Edge

    func path(in rect: CGRect) -> Path {
        let half: CGFloat = 8
        // 몸통 모서리가 둥글어도 꼬리가 떨어지지 않게 안쪽까지 겹친다.
        let overlap: CGFloat = 6
        let body: CGRect
        var triangle = Path()

        switch tail {
        case .leading:
            body = rect.inset(leading: Self.tailLength)
            triangle.addLines([
                CGPoint(x: body.minX + overlap, y: rect.midY - half),
                CGPoint(x: rect.minX, y: rect.midY),
                CGPoint(x: body.minX + overlap, y: rect.midY + half)
            ])
        case .trailing:
            body = rect.inset(trailing: Self.tailLength)
            triangle.addLines([
                CGPoint(x: body.maxX - overlap, y: rect.midY - half),
                CGPoint(x: rect.maxX, y: rect.midY),
                CGPoint(x: body.maxX - overlap, y: rect.midY + half)
            ])
        case .top:
            body = rect.inset(top: Self.tailLength)
            triangle.addLines([
                CGPoint(x: rect.midX - half, y: body.minY + overlap),
                CGPoint(x: rect.midX, y: rect.minY),
                CGPoint(x: rect.midX + half, y: body.minY + overlap)
            ])
        case .bottom:
            body = rect.inset(bottom: Self.tailLength)
            triangle.addLines([
                CGPoint(x: rect.midX - half, y: body.maxY - overlap),
                CGPoint(x: rect.midX, y: rect.maxY),
                CGPoint(x: rect.midX + half, y: body.maxY - overlap)
            ])
        }
        triangle.closeSubpath()

        return Path(roundedRect: body, cornerRadius: min(22, body.height / 2)).union(triangle)
    }
}

nonisolated private extension CGRect {
    func inset(leading: CGFloat = 0, trailing: CGFloat = 0, top: CGFloat = 0, bottom: CGFloat = 0) -> CGRect {
        CGRect(
            x: minX + leading, y: minY + top,
            width: max(0, width - leading - trailing), height: max(0, height - top - bottom)
        )
    }
}

#Preview {
    VStack(spacing: 24) {
        ForEach(Edge.allCases, id: \.self) { edge in
            SpeechBubble(tail: edge) { Text(verbatim: "밥은 먹었니?") }
        }
    }
}
