import Domain
import Foundation

/// 추천 습관 하나와, 그 습관을 할 시간에 엄마가 하는 말
struct RecommendedHabit {
    /// 고르면 그대로 습관 이름이 된다.
    let name: LocalizedStringResource
    private let warm: LocalizedStringResource
    private let cool: LocalizedStringResource
    private let angry: LocalizedStringResource

    init(
        _ name: LocalizedStringResource,
        warm: LocalizedStringResource, cool: LocalizedStringResource, angry: LocalizedStringResource
    ) {
        self.name = name
        self.warm = warm
        self.cool = cool
        self.angry = angry
    }

    func nagging(_ personality: MomPersonality) -> LocalizedStringResource {
        switch personality {
        case .warm: warm
        case .cool: cool
        case .angry: angry
        }
    }

    /// 이름이 같은 추천 습관. 추천 습관을 고른 뒤 이름을 바꿨으면 직접 만든 습관으로 본다. (R14)
    static func named(_ name: String) -> RecommendedHabit? {
        byName[name]
    }

    private static let byName = Dictionary(
        HabitCategory.allCases.flatMap(\.habits).map { (String(localized: $0.name), $0) }
    ) { first, _ in first }
}

extension HabitCategory {
    var habits: [RecommendedHabit] {
        switch self {
        case .living: Self.livingHabits
        case .exercise: Self.exerciseHabits
        case .growth: Self.growthHabits
        case .productivity: Self.productivityHabits
        case .eating: Self.eatingHabits
        case .other: Self.otherHabits
        }
    }

    private static let livingHabits: [RecommendedHabit] = [
        RecommendedHabit(
            "아침 5시에 일어나기",
            warm: "어제 깨워 달라던 5시야~ 오늘도 파이팅!",
            cool: "5시다. 안 일어나면 엄마도 모른다.",
            angry: "밥 다 됐어!! 한 번 부르면 재깍재깍 일어나야지!!"
        ),
        RecommendedHabit(
            "아침 6시에 일어나기",
            warm: "벌써 6시네~ 기지개 한번 쭉 켜고 일어나자!",
            cool: "6시다. 알람 끄고 다시 눕지 마라.",
            angry: "6시야 6시!! 5분만 더가 벌써 몇 번째야!!"
        ),
        RecommendedHabit(
            "아침 7시에 일어나기",
            warm: "7시야~ 창밖 좀 봐, 날이 밝았어!",
            cool: "7시다. 씻을 시간은 있어야지.",
            angry: "7시야!! 오늘도 뛰어나갈 거야? 얼른 일어나!!"
        ),
        RecommendedHabit(
            "침대 정리하기",
            warm: "이불만 반듯하게 펴도 하루가 달라져~",
            cool: "이불은 개고 나가라.",
            angry: "허물 벗어 놓은 것처럼 이게 뭐야!! 이불 좀 개!!"
        ),
        RecommendedHabit(
            "선크림 바르기",
            warm: "나가기 전에 선크림 꼭 바르자~",
            cool: "선크림 발라라. 나중에 후회한다.",
            angry: "그 얼굴 누가 책임져!! 선크림 바르고 나가!!"
        ),
        RecommendedHabit(
            "집 오자마자 바로 씻기",
            warm: "오늘도 고생했어~ 얼른 씻고 푹 쉬자!",
            cool: "눕기 전에 씻어라.",
            angry: "밖에서 입던 옷으로 어딜 누워!! 당장 씻어!!"
        ),
        RecommendedHabit(
            "밥 먹고 바로 설거지하기",
            warm: "맛있게 먹었지~? 그릇도 바로 씻어 두면 편해!",
            cool: "먹었으면 치워라.",
            angry: "그릇이 저절로 닦이니!! 쌓아 두지 말고 지금 해!!"
        ),
        RecommendedHabit(
            "얼굴 팩 하기",
            warm: "오늘은 팩 하는 날이야~ 잠깐 누워서 쉬자!",
            cool: "팩 할 시간이다. 붙이고 잠들지는 마라.",
            angry: "비싼 팩 사 놓고 다 말라비틀어지겠다!! 얼른 붙여!!"
        ),
        RecommendedHabit(
            "12시 이후에 휴대폰 안 쓰기",
            warm: "이제 휴대폰은 내려놓고 눈 감자~ 잘 자!",
            cool: "휴대폰 내려놔라. 내일 또 피곤하다.",
            angry: "지금이 몇 시야!! 휴대폰 당장 안 내려놔!!"
        ),
        RecommendedHabit(
            "빨래하기",
            warm: "빨래 돌릴 때 됐어~ 금방 끝나!",
            cool: "빨래 쌓였다. 돌려라.",
            angry: "빨래가 산이야 산!! 내일 신을 양말은 있니!!"
        )
    ]

    private static let exerciseHabits: [RecommendedHabit] = [
        RecommendedHabit(
            "스트레칭하기",
            warm: "스트레칭할 시간이야~ 어깨부터 쭉쭉 펴 보자!",
            cool: "스트레칭할 시간이다. 까먹지 말고 해라.",
            angry: "스트레칭하겠다며!! 밍기적거리지 말고 지금 해!!"
        ),
        RecommendedHabit(
            "조깅하기",
            warm: "바람 쐬러 한 바퀴 뛰고 올까~?",
            cool: "운동화 신어라. 나가면 반은 한 거다.",
            angry: "어제도 내일 뛴다며!! 그 내일이 오늘이야!!"
        ),
        RecommendedHabit(
            "30분 운동하기",
            warm: "딱 30분만 움직이자~ 하고 나면 개운할 거야!",
            cool: "30분이다. 길지 않다.",
            angry: "드라마는 한 시간씩 보면서 30분이 없어!!"
        ),
        RecommendedHabit(
            "홈트레이닝하기",
            warm: "매트 깔 시간이야~ 집에서도 충분히 할 수 있어!",
            cool: "매트 펴라. 나갈 필요도 없다.",
            angry: "집에서 하는 것도 안 하면 뭘 하겠니!! 매트 펴!!"
        ),
        RecommendedHabit(
            "10,000보 걷기",
            warm: "오늘 얼마나 걸었어~? 조금만 더 걸어 보자!",
            cool: "걸음 수 확인해라. 모자라면 나가라.",
            angry: "하루 종일 앉아만 있었지!! 나가서 좀 걸어!!"
        ),
        RecommendedHabit(
            "계단 이용하기",
            warm: "오늘은 계단으로 가 보자~ 천천히 올라가도 돼!",
            cool: "엘리베이터 말고 계단이다.",
            angry: "고작 몇 층 가는데 엘리베이터를 기다려!! 걸어 올라가!!"
        ),
        RecommendedHabit(
            "산책하기",
            warm: "잠깐 걷고 오자~ 하늘도 좀 보고!",
            cool: "산책할 시간이다. 겉옷 챙겨라.",
            angry: "집에만 있으니까 기운이 없지!! 나가서 바람 좀 쐬어!!"
        ),
        RecommendedHabit(
            "플랭크하기",
            warm: "플랭크할 시간이야~ 어제보다 1초만 더!",
            cool: "플랭크다. 1분이면 끝난다.",
            angry: "허리 아프다는 소리만 하지 말고 얼른 엎드려!!"
        ),
        RecommendedHabit(
            "헬스장 가기",
            warm: "헬스장 갈 시간이야~ 물통 챙겼지?",
            cool: "헬스장 가라. 회비 냈잖니.",
            angry: "헬스장에 기부하니!! 등록만 하고 왜 안 가!!"
        ),
        RecommendedHabit(
            "몸무게 재기",
            warm: "몸무게 잴 시간이야~ 숫자는 너무 신경 쓰지 말고!",
            cool: "몸무게 재라. 알아야 관리한다.",
            angry: "체중계에 먼지 쌓였다!! 눈 감지 말고 올라가!!"
        )
    ]

    private static let growthHabits: [RecommendedHabit] = [
        RecommendedHabit(
            "출근길에 뉴스레터 보기",
            warm: "출근길 심심하지~? 뉴스레터 하나 읽어 보자!",
            cool: "뉴스레터 왔을 거다. 읽어라.",
            angry: "안 읽은 메일이 몇 개야!! 하나라도 읽어!!"
        ),
        RecommendedHabit(
            "30분 독서하기",
            warm: "30분만 책이랑 놀자~ 어디까지 읽었어?",
            cool: "30분 책 볼 시간이다.",
            angry: "휴대폰은 세 시간 보면서 책은 30분도 못 봐!!"
        ),
        RecommendedHabit(
            "퇴근 후에 1시간 공부하기",
            warm: "일하느라 힘들었지~? 딱 한 시간만 더 힘내자!",
            cool: "한 시간이다. 앉으면 시작한 거다.",
            angry: "소파에 눕는 순간 끝이야!! 책상에 먼저 앉아!!"
        ),
        RecommendedHabit(
            "블로그에 글 작성하기",
            warm: "오늘은 어떤 얘기 써 볼까~? 엄마가 제일 먼저 읽을게!",
            cool: "글 써라. 짧아도 된다.",
            angry: "마지막 글이 언제야!! 쓴다 쓴다 말만 하지 말고 써!!"
        ),
        RecommendedHabit(
            "뉴스 기사 3개 보기",
            warm: "세상 소식 세 개만 읽어 볼까~?",
            cool: "기사 세 개다. 제목만 보지 마라.",
            angry: "세상이 어떻게 돌아가는지는 알고 살아야지!! 얼른 읽어!!"
        ),
        RecommendedHabit(
            "영어 단어 암기하기",
            warm: "오늘 외울 단어 몇 개야~? 소리 내서 읽어 보자!",
            cool: "단어 외워라. 어제 것도 다시 보고.",
            angry: "하루만 안 봐도 다 까먹잖아!! 얼른 외워!!"
        ),
        RecommendedHabit(
            "명상하기",
            warm: "눈 감고 숨 크게 쉬어 보자~ 잘하고 있어!",
            cool: "잠깐 앉아서 숨 골라라.",
            angry: "뭐가 그렇게 급해!! 가만히 앉아서 숨 좀 쉬어!!"
        ),
        RecommendedHabit(
            "인터넷 강의 듣기",
            warm: "강의 들을 시간이야~ 오늘은 한 강만 들어 보자!",
            cool: "강의 들어라. 결제한 거다.",
            angry: "강의 사 놓고 몇 강 들었어!! 기간 끝나기 전에 들어!!"
        ),
        RecommendedHabit(
            "오전 공부하기",
            warm: "머리 맑을 때 조금만 해 두자~ 오후가 편해져!",
            cool: "오전에 해라. 오후엔 더 하기 싫다.",
            angry: "오전 다 간다!! 언제 시작할 거야!!"
        ),
        RecommendedHabit(
            "책 읽기",
            warm: "읽던 책 마저 읽어 볼까~? 뒷얘기 궁금하잖아!",
            cool: "책 읽을 시간이다.",
            angry: "책이 냄비 받침이니!! 좀 펼쳐 봐!!"
        )
    ]

    private static let productivityHabits: [RecommendedHabit] = [
        RecommendedHabit(
            "아침 계획 세우기",
            warm: "오늘은 뭐부터 할까~? 하나씩 적어 보자!",
            cool: "계획 세워라. 5분이면 된다.",
            angry: "계획도 없이 시작하니까 맨날 허둥대지!! 얼른 세워!!"
        ),
        RecommendedHabit(
            "오늘 해야 할 일 작성하기",
            warm: "오늘 할 일 적어 볼까~? 적어 두면 마음이 편해!",
            cool: "할 일 적어라. 머리로 기억하지 말고.",
            angry: "또 까먹고 밤에 후회하지 말고 지금 적어!!"
        ),
        RecommendedHabit(
            "다음 날 일정 계획하기",
            warm: "내일 일정 미리 봐 두자~ 푹 잘 수 있을 거야!",
            cool: "내일 일정 확인해라.",
            angry: "내일 아침에 허둥대지 말고 지금 계획해!!"
        ),
        RecommendedHabit(
            "중요한 일 먼저 끝내기",
            warm: "제일 중요한 거 하나만 먼저 끝내자~ 할 수 있어!",
            cool: "중요한 것부터 해라.",
            angry: "쉬운 것만 골라서 하고 있지!! 중요한 것부터 해!!"
        ),
        RecommendedHabit(
            "플래너 작성하기",
            warm: "플래너 펼쳐 볼까~? 빈칸 채우는 재미가 있잖아!",
            cool: "플래너 써라. 빈칸이 많다.",
            angry: "플래너 1월만 쓰고 말 거야!! 오늘 칸 채워!!"
        ),
        RecommendedHabit(
            "오늘 하루 회고하기",
            warm: "오늘 하루 어땠어~? 잘한 것부터 떠올려 보자!",
            cool: "오늘 하루 돌아봐라.",
            angry: "똑같은 실수 또 할 거야!! 오늘 뭐 했는지 돌아봐!!"
        ),
        RecommendedHabit(
            "일기 쓰기",
            warm: "오늘 있었던 일 엄마한테도 들려줘~",
            cool: "일기 써라. 한 줄이라도.",
            angry: "방학 숙제처럼 몰아 쓰지 말고 오늘 건 오늘 써!!"
        ),
        RecommendedHabit(
            "가계부 쓰기",
            warm: "오늘 쓴 돈 적어 보자~ 커피값도 잊지 말고!",
            cool: "가계부 써라. 영수증 버리지 말고.",
            angry: "월급은 다 어디 갔어!! 적어야 알지!!"
        ),
        RecommendedHabit(
            "책상 정리하기",
            warm: "책상 한번 치워 볼까~? 기분도 좋아질 거야!",
            cool: "책상 치워라. 앉을 자리가 없다.",
            angry: "그게 책상이니 창고니!! 당장 치워!!"
        ),
        RecommendedHabit(
            "내일 입을 옷 미리 준비하기",
            warm: "내일 입을 옷 골라 두자~ 날씨도 한번 보고!",
            cool: "옷 꺼내 둬라. 아침에 바쁘다.",
            angry: "아침마다 입을 옷 없다고 하지 말고 지금 꺼내 놔!!"
        )
    ]

    private static let eatingHabits: [RecommendedHabit] = [
        RecommendedHabit(
            "영양제 챙겨 먹기",
            warm: "영양제 먹을 시간이야~ 물이랑 같이 꿀꺽!",
            cool: "영양제 먹어라. 장식품 아니다.",
            angry: "사 준 영양제 그대로 있더라!! 얼른 챙겨 먹어!!"
        ),
        RecommendedHabit(
            "물 2L 마시기",
            warm: "물 마실 시간이야~ 한 컵 더 마시자!",
            cool: "물 마셔라. 커피는 물 아니다.",
            angry: "커피만 마시고 물은 안 마시지!! 지금 한 컵 마셔!!"
        ),
        RecommendedHabit(
            "아침에 물 한 잔 마시기",
            warm: "잘 잤어~? 물 한 잔부터 마시자!",
            cool: "일어났으면 물부터 마셔라.",
            angry: "눈 뜨자마자 휴대폰부터 보지 말고 물부터 마셔!!"
        ),
        RecommendedHabit(
            "아침 챙겨 먹기",
            warm: "아침은 먹고 나가야지~ 든든해야 힘이 나!",
            cool: "아침 먹어라. 빈속으로 나가지 말고.",
            angry: "아침 거르지 말랬지!! 한 숟갈이라도 먹고 나가!!"
        ),
        RecommendedHabit(
            "샐러드 먹기",
            warm: "오늘은 샐러드 어때~? 드레싱은 조금만!",
            cool: "채소 먹어라.",
            angry: "고기만 골라 먹지 말고 풀도 좀 먹어!!"
        ),
        RecommendedHabit(
            "견과류 먹기",
            warm: "견과류 한 줌 먹자~ 고소하고 맛있잖아!",
            cool: "견과류 먹어라. 한 줌만.",
            angry: "과자 집어 먹을 손으로 견과류 먹어!!"
        ),
        RecommendedHabit(
            "차 마시기",
            warm: "따뜻한 차 한잔하면서 쉬어 가자~",
            cool: "차 마셔라. 잠깐 쉬고.",
            angry: "쉬지도 않고 뭐 하는 거야!! 차 한잔하면서 숨 좀 돌려!!"
        ),
        RecommendedHabit(
            "과일 먹기",
            warm: "과일 먹을 시간이야~ 엄마가 깎아 줬으면 좋을 텐데!",
            cool: "과일 먹어라. 썩기 전에.",
            angry: "깎기 귀찮다고 안 먹지!! 냉장고에서 다 썩는다!!"
        ),
        RecommendedHabit(
            "집밥 먹기",
            warm: "오늘은 집밥 먹자~ 계란 하나만 부쳐도 맛있어!",
            cool: "집에서 먹어라. 배달 말고.",
            angry: "또 배달시키려고!! 냉장고 열어서 밥해 먹어!!"
        ),
        RecommendedHabit(
            "야식 안 먹기",
            warm: "출출해도 조금만 참자~ 내일 아침에 맛있는 거 먹자!",
            cool: "야식 먹지 마라. 내일 붓는다.",
            angry: "이 시간에 무슨 라면이야!! 냄비 내려놔!!"
        )
    ]

    private static let otherHabits: [RecommendedHabit] = [
        RecommendedHabit(
            "반려동물과 산책하기",
            warm: "꼬리 흔들면서 기다리고 있겠다~ 같이 나가자!",
            cool: "산책시켜라. 기다린다.",
            angry: "데려올 땐 매일 산책시킨다며!! 얼른 나가!!"
        ),
        RecommendedHabit(
            "반려식물 물 주기",
            warm: "화분에 물 줄 때 됐어~ 잎도 한번 들여다봐 주고!",
            cool: "화분에 물 줘라. 흙부터 만져 보고.",
            angry: "또 말려 죽일 거야!! 물 좀 줘!!"
        ),
        RecommendedHabit(
            "청소하기",
            warm: "조금만 치우면 금방 깨끗해져~ 음악 틀고 시작하자!",
            cool: "청소해라. 바닥부터.",
            angry: "발 디딜 데가 없다!! 청소기 좀 돌려!!"
        ),
        RecommendedHabit(
            "환기하기",
            warm: "창문 열고 바람 한번 쐬자~ 상쾌할 거야!",
            cool: "창문 열어라. 10분이면 된다.",
            angry: "방에서 냄새난다!! 창문 좀 열어!!"
        ),
        RecommendedHabit(
            "분리수거하기",
            warm: "분리수거하는 날이야~ 나가는 김에 바람도 쐬고!",
            cool: "분리수거해라. 라벨 떼고.",
            angry: "재활용이 현관까지 쌓였다!! 얼른 내다 놔!!"
        ),
        RecommendedHabit(
            "안 쓰는 가전제품 콘센트 빼기",
            warm: "안 쓰는 콘센트 뽑았는지 한번 봐 줘~",
            cool: "콘센트 뽑아라. 전기세 나간다.",
            angry: "전기세는 누가 내니!! 안 쓰는 건 뽑으라고 했지!!"
        ),
        RecommendedHabit(
            "텀블러 사용하기",
            warm: "나갈 때 텀블러 챙겼어~? 예쁜 걸로 가져가!",
            cool: "텀블러 가져가라. 사 놓고 안 쓰지 말고.",
            angry: "텀블러만 몇 개야!! 하나라도 들고 나가!!"
        ),
        RecommendedHabit(
            "활짝 웃기",
            warm: "한번 활짝 웃어 보자~ 웃는 얼굴이 제일 예뻐!",
            cool: "웃어라. 돈 드는 거 아니다.",
            angry: "얼굴 좀 펴!! 웃는 게 그렇게 어려워!!"
        ),
        RecommendedHabit(
            "셀프 칭찬하기",
            warm: "오늘 잘한 거 하나만 말해 볼까~? 엄마도 칭찬해 줄게!",
            cool: "스스로 칭찬해 줘라. 잘하고 있다.",
            angry: "왜 맨날 자기한테만 모질어!! 얼른 칭찬해 줘!!"
        ),
        RecommendedHabit(
            "부모님께 연락하기",
            warm: "목소리 듣고 싶네~ 전화 한 통 해 줄래?",
            cool: "전화해라. 짧아도 된다.",
            angry: "너는 꼭 무슨 일 있어야 전화하더라!! 지금 해!!"
        )
    ]
}
