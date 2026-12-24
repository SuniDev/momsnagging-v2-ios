/// 매주 같은 때에 하는 잔소리 (R13)
public enum RegularNagging: String, CaseIterable, Sendable {
    case mondayMorning
    case tuesdayNoon
    case wednesdayNight
    case thursdayAfternoon
    case fridayAfternoon
    case fridayNight
    case saturdayMorning
    case saturdayNight
    case sundayMorning

    public var weekday: Weekday {
        switch self {
        case .mondayMorning: .monday
        case .tuesdayNoon: .tuesday
        case .wednesdayNight: .wednesday
        case .thursdayAfternoon: .thursday
        case .fridayAfternoon, .fridayNight: .friday
        case .saturdayMorning, .saturdayNight: .saturday
        case .sundayMorning: .sunday
        }
    }

    public var time: TimeOfDay {
        let hour = switch self {
        case .mondayMorning: 7
        case .tuesdayNoon: 12
        case .wednesdayNight, .fridayNight, .saturdayNight: 22
        case .thursdayAfternoon: 16
        case .fridayAfternoon: 14
        case .saturdayMorning: 10
        case .sundayMorning: 8
        }
        return TimeOfDay(hour: hour, minute: 0)
    }
}
