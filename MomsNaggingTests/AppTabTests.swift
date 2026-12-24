import Testing
import UIKit
@testable import MomsNagging

@Suite("탭")
struct AppTabTests {
    @Test("홈, 성적표, 마이 순서로 세 개다")
    func order() {
        #expect(AppTab.allCases.map { String(localized: $0.title) } == ["홈", "성적표", "마이"])
    }

    @Test("탭 아이콘이 실제로 있다", arguments: AppTab.allCases)
    func symbolExists(tab: AppTab) {
        #expect(UIImage(systemName: tab.symbol) != nil)
    }
}
