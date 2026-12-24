import Foundation

/// 추천 습관의 분류. 분류마다 열 개씩 있다.
enum HabitCategory: CaseIterable {
    case living, exercise, growth, productivity, eating, other

    var name: LocalizedStringResource {
        switch self {
        case .living: "생활"
        case .exercise: "운동"
        case .growth: "성장"
        case .productivity: "생산성"
        case .eating: "식습관"
        case .other: "기타"
        }
    }

    var symbol: String {
        switch self {
        case .living: "sofa"
        case .exercise: "figure.run"
        case .growth: "book"
        case .productivity: "stopwatch"
        case .eating: "carrot"
        case .other: "bubbles.and.sparkles"
        }
    }

    /// 고르면 그대로 습관 이름이 된다.
    var habits: [LocalizedStringResource] {
        switch self {
        case .living: [
            "아침 5시에 일어나기", "아침 6시에 일어나기", "아침 7시에 일어나기", "침대 정리하기", "선크림 바르기",
            "집 오자마자 바로 씻기", "밥 먹고 바로 설거지하기", "얼굴 팩 하기", "12시 이후에 휴대폰 안 쓰기", "빨래하기"
        ]
        case .exercise: [
            "스트레칭하기", "조깅하기", "30분 운동하기", "홈트레이닝하기", "10,000보 걷기",
            "계단 이용하기", "산책하기", "플랭크하기", "헬스장 가기", "몸무게 재기"
        ]
        case .growth: [
            "출근길에 뉴스레터 보기", "30분 독서하기", "퇴근 후에 1시간 공부하기", "블로그에 글 작성하기", "뉴스 기사 3개 보기",
            "영어 단어 암기하기", "명상하기", "인터넷 강의 듣기", "오전 공부하기", "책 읽기"
        ]
        case .productivity: [
            "아침 계획 세우기", "오늘 해야 할 일 작성하기", "다음 날 일정 계획하기", "중요한 일 먼저 끝내기", "플래너 작성하기",
            "오늘 하루 회고하기", "일기 쓰기", "가계부 쓰기", "책상 정리하기", "내일 입을 옷 미리 준비하기"
        ]
        case .eating: [
            "영양제 챙겨 먹기", "물 2L 마시기", "아침에 물 한 잔 마시기", "아침 챙겨 먹기", "샐러드 먹기",
            "견과류 먹기", "차 마시기", "과일 먹기", "집밥 먹기", "야식 안 먹기"
        ]
        case .other: [
            "반려동물과 산책하기", "반려식물 물 주기", "청소하기", "환기하기", "분리수거하기",
            "안 쓰는 가전제품 콘센트 빼기", "텀블러 사용하기", "활짝 웃기", "셀프 칭찬하기", "부모님께 연락하기"
        ]
        }
    }
}
