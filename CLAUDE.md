# 작업 규칙

이 저장소는 AI가 구현하고 사람이 검수한다. 답변, 문서, 커밋, PR은 모두 한국어로 쓴다.

## 먼저 읽을 것

- `docs/screens.md` 화면별 동작과 입력 조건
- `docs/rules.md` 계산 규칙(R1~R16)과 예시
- `docs/roadmap.md` 단계와 완료 기준

명세와 코드가 다르면 명세가 맞다. 명세가 틀렸다고 판단되면 코드를 고치기 전에 먼저 물어보고, 명세를 고치는 변경을 같은 PR에 넣는다.

## 진행 방식

- 로드맵의 한 단계가 PR 하나다. 커지면 단계 안에서 나눈다.
- `main`에 직접 올리지 않는다. 머지는 사람이 한다.
- PR 본문에는 다음을 쓴다.
  1. 무엇이 바뀌었나
  2. 화면 캡처 (화면이 바뀐 경우)
  3. 직접 확인할 것 3개
  4. 테스트 결과와 확인하지 못한 것
- 명세에 없는 기능을 더하지 않는다. 필요해 보이면 PR 본문에 제안으로 적는다.

## 기술

- Xcode 26.2, Swift 6.2(언어 모드 6), 최소 iOS 26
- SwiftUI, Observation, SwiftData, Swift Concurrency, UserNotifications, Swift Testing
- 외부 라이브러리는 먼저 물어보고 넣는다.

## 구조

- **계산 규칙은 로컬 Swift 패키지 `Domain`에만 둔다.** SwiftUI, SwiftData, UserNotifications를 가져오지 않는다. 현재 시각과 달력은 밖에서 받는다.
- 화면은 SwiftData를 직접 쓰지 않고 저장소 프로토콜을 거친다.
- SwiftData는 메인 스레드에서만 쓴다.
- 나중에 iCloud 동기화를 붙일 수 있게 모델을 만든다. 고유 제약을 쓰지 않고, 속성에는 기본값을 주거나 옵셔널로 두고, 관계는 옵셔널로 둔다.
- 빌드 설정은 `Config/*.xcconfig`에만 쓴다. 프로젝트 파일의 Build Settings에는 넣지 않는다.
- 색과 글꼴은 `DesignSystem`에 있는 것을 쓴다. 화면에 색 값이나 글자 크기를 직접 적지 않는다.
- 화면 문구는 String Catalog에 모은다. 엄마 성격별 문구는 코드에 흩어 두지 않는다.

## 테스트

- 규칙을 구현할 때는 `docs/rules.md`의 예시를 먼저 테스트로 옮긴다.
- 테스트 이름에 규칙 번호를 넣는다. 예: `R7 주 3회를 세 번 지키면 100%`
- 버그를 고칠 때는 그 버그를 재현하는 테스트를 먼저 만든다.
- PR을 올리기 전에 빌드와 전체 테스트를 돌린다.

```bash
swift test --package-path Packages/Domain
xcodebuild test -project MomsNagging.xcodeproj -scheme MomsNagging -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.2' CODE_SIGNING_ALLOWED=NO
```

## 올리지 않는 것

이 저장소는 공개다.

- 키, 인증서, 계정 정보, v1의 Firebase · 카카오 · 구글 설정 파일
- v1 소스코드, 팀원 이름과 연락처, 팀 내부 문서 링크
- 앱에서 쓰지 않는 v1 이미지. 앱에 쓰는 그림은 저장소 주인이 허락해서 `Assets.xcassets`에 넣었다. 로그인 · 공유 버튼 같은 다른 회사 로고는 넣지 않는다.

## 커밋

- 한 커밋에는 한 가지 변경만 담는다.
- 메시지 첫 줄에 무엇을 했는지 쓴다. 푸터는 붙이지 않는다.
