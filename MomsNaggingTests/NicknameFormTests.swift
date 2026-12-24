import Domain
import Testing
@testable import MomsNagging

@Suite("호칭 설정")
struct NicknameFormTests {
    @Test("아무것도 고르지 않으면 끝낼 수 없다")
    func nothingSelected() {
        #expect(NicknameForm().nickname == nil)
    }

    @Test("아들과 딸은 고르기만 하면 된다")
    func sonAndDaughter() {
        #expect(NicknameForm(choice: .son).nickname == .son)
        #expect(NicknameForm(choice: .daughter, customText: "강아지!").nickname == .daughter)
    }

    @Test("기타를 고르고 아직 쓰지 않았으면 끝낼 수 없지만 틀렸다고 하지도 않는다")
    func emptyCustom() {
        let form = NicknameForm(choice: .other)
        #expect(form.nickname == nil)
        #expect(!form.isCustomTextInvalid)
    }

    @Test("공백만 쓰거나 조건에 맞지 않으면 틀렸다고 알려준다", arguments: ["  ", "강아지!", "가나다라마바사아자차카"])
    func invalidCustom(text: String) {
        let form = NicknameForm(choice: .other, customText: text)
        #expect(form.nickname == nil)
        #expect(form.isCustomTextInvalid)
    }

    @Test("딸로 바꿨다가 기타로 돌아와도 쓰던 글자가 남아 있다")
    func keepsText() {
        var form = NicknameForm(choice: .other, customText: "콩이")
        form.choice = .daughter
        form.choice = .other
        #expect(form.nickname?.text == "콩이")
    }

    @Test("이미 쓰는 호칭을 바꿀 때는 그 호칭에서 시작한다", arguments: [
        Nickname.son, .daughter, Nickname(custom: "콩이")!
    ])
    func current(nickname: Nickname) {
        #expect(NicknameForm(nickname).nickname == nickname)
    }
}
