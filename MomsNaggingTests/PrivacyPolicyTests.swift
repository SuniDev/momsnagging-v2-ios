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

    /// App Store에 적은 공개 페이지. 앱과 다른 약속을 하지 않게 한다.
    @Test("공개 페이지의 문구와 순서가 앱과 같다")
    func publicPage() throws {
        let page = URL(filePath: #filePath).deletingLastPathComponent()
            .appending(path: "../site/privacy/index.html").standardized
        let html = try String(contentsOf: page, encoding: .utf8)
        let published = html.matches(of: /<(?:h2|p)>(.+)<\/(?:h2|p)>/).map { String($0.output.1) }

        let sections = PrivacyPolicy.sections(
            contactEmail: AppInfo.contactEmail, effectiveDate: AppInfo.privacyEffectiveDate
        )
        let expected = sections.enumerated().flatMap { index, section in
            ["\(index + 1). \(String(localized: section.title))", String(localized: section.text)]
        }
        #expect(sections.count == 6)
        #expect(published.filter { $0 != "iPhone 앱 ‘엄마의 잔소리’" } == expected)
    }
}
