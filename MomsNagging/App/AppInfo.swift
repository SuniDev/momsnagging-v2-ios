import UIKit

/// `Config/`에서 정한 앱 정보
enum AppInfo {
    static let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""

    /// 문의 메일 주소. 아직 정하지 않았으면 `nil`이고 문의하기를 보여주지 않는다.
    static let contactEmail = value(for: "ContactEmail")

    /// 개인정보처리방침 시행일. 아직 정하지 않았으면 `nil`이고 시행일 항목을 보여주지 않는다.
    static let privacyEffectiveDate = value(for: "PrivacyEffectiveDate")

    private static func value(for key: String) -> String? {
        (Bundle.main.object(forInfoDictionaryKey: key) as? String).flatMap { $0.isEmpty ? nil : $0 }
    }

    /// 제목과 기기 정보를 채운 문의 메일
    static func contactURL(to email: String) -> URL? {
        var url = URLComponents()
        url.scheme = "mailto"
        url.path = email
        url.queryItems = [
            URLQueryItem(name: "subject", value: String(localized: "[엄마의 잔소리] 문의")),
            URLQueryItem(name: "body", value: "\n\n\n— \(version), iOS \(UIDevice.current.systemVersion)")
        ]
        return url.url
    }
}
