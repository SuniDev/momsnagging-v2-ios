import Domain
import Foundation

/// 알림에 보여줄 글. 본문은 언제나 `{호칭}, {잔소리 문구}`다. (R14)
struct NaggingText: Equatable {
    let title: String
    let body: String

    init(_ nagging: Nagging, for profile: UserProfile) {
        let personality = profile.personality
        let phrase: LocalizedStringResource
        switch nagging.reason {
        case .item(_, let itemTitle):
            title = itemTitle
            phrase = RecommendedHabit.named(itemTitle)?.nagging(personality)
                ?? personality.itemNagging(for: itemTitle, at: nagging.moment)
        case .weeklyReport:
            title = String(localized: "주간 평가")
            phrase = personality.weeklyReportNagging
        case .regular(let regular):
            title = String(localized: "엄마")
            phrase = personality.nagging(regular)
        case .absence:
            title = String(localized: "엄마")
            phrase = personality.absenceNagging
        }
        body = String(localized: "\(profile.nickname.text), \(String(localized: phrase))")
    }
}

extension MomPersonality {
    /// 직접 만든 일정에 하는 말. 할 일과 습관에 모두 어울려야 한다.
    var itemNaggings: [LocalizedStringResource] {
        switch self {
        case .warm: [
            "할 시간이야~ 엄마가 응원할게!",
            "잊지 않았지~? 지금 하면 딱 좋아!",
            "조금만 힘내자~ 금방 끝날 거야!",
            "하기로 한 거 기억나지~? 지금 해 보자!",
            "오늘도 잘할 수 있어~ 하나씩 해 보자!"
        ]
        case .cool: [
            "할 시간이다.",
            "하기로 한 거다. 지금 해라.",
            "미루지 마라.",
            "까먹었을까 봐 말한다.",
            "지금 하면 끝난다."
        ]
        case .angry: [
            "하겠다며!! 지금 당장 해!!",
            "엄마가 두 번 말해야 하니!!",
            "또 까먹고 있었지!! 얼른 해!!",
            "이따가 한다고 한 게 언제야!!",
            "말로만 하지 말고 움직여!!"
        ]
        }
    }

    /// 같은 일정에는 날마다, 같은 날에는 일정마다 다른 말을 한다. 다시 예약해도 그 날짜의 말은 그대로다.
    fileprivate func itemNagging(for title: String, at moment: Nagging.Moment) -> LocalizedStringResource {
        var turn = title.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        if case .once(let day, _) = moment, let firstDay = CalendarDay(year: 2000, month: 1, day: 1) {
            turn += abs(firstDay.days(until: day))
        }
        return itemNaggings[turn % itemNaggings.count]
    }

    var weeklyReportNagging: LocalizedStringResource {
        switch self {
        case .warm: "지난주 성적 나왔어~ 엄마랑 같이 보자!"
        case .cool: "지난주 성적 나왔다. 확인해라."
        case .angry: "지난주 성적 나왔어!! 얼른 와서 직접 봐!!"
        }
    }

    var absenceNagging: LocalizedStringResource {
        switch self {
        case .warm: "요즘 많이 바빴어~? 오늘은 하나만 같이 해 보자!"
        case .cool: "사흘째 소식이 없구나. 하나라도 해라."
        case .angry: "너는 누굴 닮아서 그렇게 게으르니!!"
        }
    }

    func nagging(_ regular: RegularNagging) -> LocalizedStringResource {
        switch self {
        case .warm: warmNagging(regular)
        case .cool: coolNagging(regular)
        case .angry: angryNagging(regular)
        }
    }

    private func warmNagging(_ regular: RegularNagging) -> LocalizedStringResource {
        switch regular {
        case .mondayMorning: "엄마는 너 믿어~ 이번 주도 파이팅!"
        case .tuesdayNoon: "점심은 먹었어~? 맛있는 거 먹어!"
        case .wednesdayNight: "어디야~? 조심해서 들어와!"
        case .thursdayAfternoon: "쉬는 것도 중요해~ 쉬엄쉬엄해!"
        case .fridayAfternoon: "오늘 어디 놀러 가~? 할 일은 하고 재밌게 놀아!"
        case .fridayNight: "불금이네~ 재밌게 놀고 조심히 들어와!"
        case .saturdayMorning: "푹 잤어~? 해가 중천이야, 이제 일어나자!"
        case .saturdayNight: "이번 한 주는 어땠어~? 엄마한테 얘기해 줘!"
        case .sundayMorning: "밥 다 됐어~ 일어나서 밥 먹자!"
        }
    }

    private func coolNagging(_ regular: RegularNagging) -> LocalizedStringResource {
        switch regular {
        case .mondayMorning: "월요일이다. 이번 주도 하던 대로 해라."
        case .tuesdayNoon: "밥은 먹고 다니니. 밥 챙겨 먹어라."
        case .wednesdayNight: "지금 어디니. 일찍 들어와라."
        case .thursdayAfternoon: "쉬었다 해라. 쉬는 것도 중요하다."
        case .fridayAfternoon: "놀러 가더라도 할 일은 하고 가라."
        case .fridayNight: "불금이라고 어디 갔니. 얼른 들어와라."
        case .saturdayMorning: "10시다. 이제 일어나라."
        case .saturdayNight: "이번 한 주는 어땠니. 일기에 적어 둬라."
        case .sundayMorning: "밥 먹어라. 다시 자더라도 먹고 자라."
        }
    }

    private func angryNagging(_ regular: RegularNagging) -> LocalizedStringResource {
        switch regular {
        case .mondayMorning: "월요일부터 늦잠 잘 거야!! 얼른 일어나!!"
        case .tuesdayNoon: "밥 또 대충 때우려고!! 제대로 챙겨 먹어!!"
        case .wednesdayNight: "지금 어디야!! 왜 안 들어와!!"
        case .thursdayAfternoon: "쉬지도 않고 하면 탈 나!! 물 마시고 좀 쉬어!!"
        case .fridayAfternoon: "놀 생각만 하고 있지!! 할 일은 하고 나가!!"
        case .fridayNight: "지금이 몇 시인데 아직도 밖이야!! 얼른 들어와!!"
        case .saturdayMorning: "해가 중천이다 중천!! 어젯밤에 안 자고 뭐 했어!!"
        case .saturdayNight: "일주일이 그냥 갔지!! 뭐 했는지 일기라도 써!!"
        case .sundayMorning: "밥 먹어!! 밥 다 됐어, 빨리 일어나!!"
        }
    }
}
