import SwiftUI

/// 앱에서 쓰는 글자 모양. 기기의 글자 크기 설정에 맞춰 커지고 작아진다.
enum AppFont: CaseIterable {
    /// 화면 안의 가장 큰 제목
    case title
    /// 화면 이름
    case heading
    case bodyStrong
    case body
    case labelStrong
    case label
    case caption

    enum Weight: String, CaseIterable {
        case regular = "Pretendard-Regular"
        case semiBold = "Pretendard-SemiBold"
        case bold = "Pretendard-Bold"
    }

    var weight: Weight {
        switch self {
        case .title, .labelStrong: .semiBold
        case .heading, .bodyStrong: .bold
        case .body, .label, .caption: .regular
        }
    }

    var size: CGFloat {
        switch self {
        case .title: 20
        case .heading: 18
        case .bodyStrong, .body: 16
        case .labelStrong, .label: 14
        case .caption: 12
        }
    }

    private var textStyle: Font.TextStyle {
        switch self {
        case .title: .title3
        case .heading: .headline
        case .bodyStrong, .body: .body
        case .labelStrong, .label: .subheadline
        case .caption: .caption
        }
    }

    var font: Font {
        .custom(weight.rawValue, size: size, relativeTo: textStyle)
    }
}

extension Font {
    static func app(_ style: AppFont) -> Font {
        style.font
    }
}
