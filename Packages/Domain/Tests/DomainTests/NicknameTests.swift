import Foundation
import Testing
@testable import Domain

@Suite("호칭")
struct NicknameTests {
    @Test("한글, 영어, 숫자, 띄어쓰기 1~10자를 쓸 수 있다", arguments: [
        "콩", "우리 강아지", "Suni", "1호", "ㅋㅋ", "가나다라마바사아자차", "a b c d e"
    ])
    func valid(input: String) {
        #expect(Nickname(custom: input) != nil)
    }

    @Test("다른 글자가 있거나 길면 쓸 수 없다", arguments: [
        "", " ", "   ", "가나다라마바사아자차카", "강아지!", "🐶", "우리\n강아지", "犬", "콩_이"
    ])
    func invalid(input: String) {
        #expect(Nickname(custom: input) == nil)
    }

    @Test("앞뒤 공백은 지우고, 지운 뒤의 글자 수를 센다")
    func trims() {
        #expect(Nickname(custom: "  콩이 ") == Nickname(custom: "콩이"))
        #expect(Nickname(custom: " 가나다라마바사아자차 ") != nil)
    }

    @Test("자음과 모음이 나뉜 한글도 같은 글자로 본다")
    func decomposedHangul() {
        let decomposed = "강아지".decomposedStringWithCanonicalMapping
        #expect(decomposed.unicodeScalars.count > 3)
        #expect(Nickname(custom: decomposed) == Nickname(custom: "강아지"))
    }
}
