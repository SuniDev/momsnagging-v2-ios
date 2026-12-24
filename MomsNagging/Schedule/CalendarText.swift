import Domain
import Foundation

// 날짜와 요일을 보여줄 때 쓰는 문구

extension Weekday {
    var shortName: LocalizedStringResource {
        switch self {
        case .monday: "월"
        case .tuesday: "화"
        case .wednesday: "수"
        case .thursday: "목"
        case .friday: "금"
        case .saturday: "토"
        case .sunday: "일"
        }
    }
}

extension CalendarDay {
    /// 예: `26.12.25`
    var shortText: String {
        String(format: "%02d.%02d.%02d", year % 100, month, day)
    }

    /// 예: `2026.12.25 (금)`
    var fullText: String {
        String(format: "%d.%02d.%02d (%@)", year, month, day, String(localized: weekday.shortName))
    }

    /// 예: `12월 25일`
    var monthAndDay: String {
        String(localized: "\(month)월 \(day)일")
    }

    /// VoiceOver가 읽는 날짜. 예: `12월 25일 금요일`
    var spokenText: String {
        String(localized: "\(monthAndDay) \(String(localized: weekday.shortName))요일")
    }
}
