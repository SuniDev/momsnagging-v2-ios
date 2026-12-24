import Foundation

/// 엄마가 부르는 호칭
public enum Nickname: Hashable, Sendable {
    case son
    case daughter
    /// 직접 쓴 호칭. `init(custom:)`으로 만들어 언제나 조건에 맞는다.
    case custom(Custom)

    public struct Custom: Hashable, Sendable {
        public let text: String

        /// 한글, 영어, 숫자, 띄어쓰기 1~10자가 아니면 `nil`이다. 앞뒤 공백은 지운다.
        init?(_ input: String) {
            let text = input
                .precomposedStringWithCanonicalMapping
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard text.wholeMatch(of: /[ㄱ-ㅎㅏ-ㅣ가-힣a-zA-Z0-9 ]{1,10}/) != nil else { return nil }
            self.text = text
        }
    }

    public init?(custom input: String) {
        guard let custom = Custom(input) else { return nil }
        self = .custom(custom)
    }
}
