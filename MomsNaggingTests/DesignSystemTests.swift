import SwiftUI
import Testing
import UIKit
@testable import MomsNagging

@Suite("색과 글꼴")
struct DesignSystemTests {
    @Test("글꼴 파일이 앱에 들어 있고 이름이 맞다", arguments: AppFont.Weight.allCases)
    func fontIsRegistered(weight: AppFont.Weight) {
        #expect(UIFont(name: weight.rawValue, size: 16)?.fontName == weight.rawValue)
    }

    @Test("화면 명세의 색과 값이 같다", arguments: [
        ("Brand", 0xF43E51), ("BrandMedium", 0xFF8390), ("BrandLight", 0xF9C2C8), ("BrandSoft", 0xFFE8EA),
        ("Highlight", 0xFFCA40), ("HighlightMedium", 0xFFE082), ("HighlightLight", 0xFFECB3), ("HighlightSoft", 0xFFF6E6),
        ("TextPrimary", 0x111111), ("TextSecondary", 0x777777), ("TextTertiary", 0x999999), ("TextDisabled", 0xC7C7C7),
        ("Surface", 0xFEFEFE), ("SurfaceMuted", 0xF5F5F5), ("Divider", 0xEEEEEE), ("Outline", 0xE4E4E4),
        ("Danger", 0xFC2F2F), ("Positive", 0x3077FF)
    ])
    func colorMatchesSpec(name: String, expected: Int) throws {
        let color = try #require(UIColor(named: name))
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0
        #expect(color.getRed(&red, green: &green, blue: &blue, alpha: nil))

        let actual = [red, green, blue].reduce(0) { $0 << 8 | Int(($1 * 255).rounded()) }
        #expect(actual == expected)
    }
}
