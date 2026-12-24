import Foundation
import Testing
@testable import MomsNagging

@Suite("탭")
struct AppTabTests {
    @Test("홈, 성적표, 마이 순서로 세 개다")
    func order() {
        #expect(AppTab.allCases.map { String(localized: $0.title) } == ["홈", "성적표", "마이"])
    }
}
