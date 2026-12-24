import Foundation
import Testing
@testable import MomsNagging

@Suite("앱 정보")
struct AppInfoTests {
    @Test("문의 메일에 받는 주소와 제목, 앱 버전이 들어간다")
    func contact() throws {
        let url = try #require(AppInfo.contactURL(to: "help@example.com"))
        let mail = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
        #expect(mail.scheme == "mailto")
        #expect(mail.path == "help@example.com")
        #expect(mail.queryItems?.first { $0.name == "subject" }?.value == "[엄마의 잔소리] 문의")
        let body = try #require(mail.queryItems?.first { $0.name == "body" }?.value)
        #expect(!AppInfo.version.isEmpty)
        #expect(body.contains(AppInfo.version))
    }
}
