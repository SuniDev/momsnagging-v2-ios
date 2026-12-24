import Foundation

/// 글자 수가 정해진 입력칸의 값
public struct LimitedText: Hashable, Sendable {
    /// 화면에 쓴 그대로의 글자
    public var input: String
    public let limit: Int

    public init(_ input: String = "", limit: Int) {
        self.input = input
        self.limit = limit
    }

    /// 앞뒤 공백을 뺀 글자
    public var text: String { input.trimmingCharacters(in: .whitespacesAndNewlines) }
    public var count: Int { text.count }
    public var isTooLong: Bool { count > limit }

    /// 비어 있거나 너무 길면 `nil`이다.
    public var value: String? { text.isEmpty || isTooLong ? nil : text }
}
