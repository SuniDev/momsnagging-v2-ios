import Foundation
import Testing
@testable import MomsNagging

@Suite("개인정보처리방침")
struct PrivacyPolicyTests {
    @Test("문의 메일 주소와 시행일은 정한 것만 보여준다")
    func optionalSections() {
        let titles = { (email: String?, date: String?) in
            PrivacyPolicy.sections(contactEmail: email, effectiveDate: date)
                .dropFirst(4).map { String(localized: $0.title) }
        }
        #expect(titles(nil, nil) == [])
        #expect(titles("help@example.com", nil) == ["문의"])
        #expect(titles(nil, "2027년 1월 1일") == ["시행일"])
        #expect(titles("help@example.com", "2027년 1월 1일") == ["문의", "시행일"])
    }

    @Test("정한 메일 주소와 시행일이 문구에 들어간다")
    func values() {
        let texts = PrivacyPolicy.sections(contactEmail: "help@example.com", effectiveDate: "2027년 1월 1일")
            .map { String(localized: $0.text) }
        #expect(texts[4].contains("help@example.com으로 보내"))
        #expect(texts[5].contains("2027년 1월 1일부터"))
    }
}
