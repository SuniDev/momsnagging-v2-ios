# 엄마의 잔소리 v2

엄마 말투로 잔소리해 주는 습관 · 할 일 iOS 앱입니다. 2022년에 팀으로 출시했던 앱을 2026년에 혼자 다시 만듭니다.

> 지금은 **8단계(마무리)까지 끝났고, 출시를 준비하고 있습니다.** 습관과 할 일을 하고, 잔소리 알림을 받고, 일기를 쓰고, 월요일마다 엄마가 주는 성적표를 볼 수 있습니다. 진행 상황은 [로드맵](docs/roadmap.md)에 있습니다.

## 출발점

- **v1 (2022):** 10인 팀이 만들어 App Store에 출시했습니다. UIKit · RxSwift 앱이고, 소셜 로그인과 서버가 있어야 동작했습니다. 지금은 서버와 앱 배포가 모두 끝났습니다.
- **v2 (2026):** v1의 화면과 기능을 기준으로 처음부터 새로 만듭니다. 그림은 v1 것을 쓰고, 코드는 가져오지 않습니다.

## 무엇이 달라지나

| | v1 | v2 |
|---|---|---|
| 시작 | 소셜 로그인, ID 설정 | 로그인 없이 바로 시작 |
| 데이터 | 서버 | 기기 안에 저장 (SwiftData) |
| 잔소리 알림 | 서버 푸시 | 앱이 예약하는 알림 |
| 화면 | UIKit, SnapKit | SwiftUI, Observation |
| 비동기 | RxSwift | Swift Concurrency |
| 테스트 | 없음 | Swift Testing, GitHub Actions |
| 외부 라이브러리 | 약 20개 | 없이 시작 |

개발 환경은 Xcode 26.2, Swift 6.2, 최소 지원 버전은 iOS 26입니다.

## 실행하기

Xcode 26.2로 `MomsNagging.xcodeproj`를 열고 시뮬레이터에서 실행합니다. 따로 설치할 것은 없습니다.

디버그 빌드의 마이 탭에서 `개발용` → `예시 일정 넣기`를 누르면 여러 상태의 일정을 한 번에 볼 수 있습니다. `6주 전에 시작한 것으로 하기`를 누르고 앱을 다시 열면 주간 평가와 상장, 성적표를 확인할 수 있습니다. `개발용` → `예약된 알림`에서는 앞으로 올 알림을, `색 · 글꼴 · 그림`에서는 앱에 쓴 그림을 모두 볼 수 있습니다.

실제 기기에서 실행하려면 `Config/Local.xcconfig` 파일을 만들고 본인 팀 ID를 적습니다. 이 파일은 저장소에 올라가지 않습니다.

```
DEVELOPMENT_TEAM = 팀ID
```

## 폴더

| 폴더 | 내용 |
|---|---|
| `MomsNagging/Features/` | 앱 화면 |
| `MomsNagging/Nagging/` | 알림 예약과 엄마 성격별 잔소리 문구 |
| `MomsNagging/DesignSystem/` | 색, 글꼴, 말풍선, 버튼 |
| `MomsNagging/Storage/` | SwiftData 저장. 화면은 프로토콜로만 쓴다 |
| `Packages/Domain/` | 날짜, 반복, 성적 같은 계산 규칙. 화면이나 저장 방식을 모른다 |
| `MomsNaggingTests/` | 앱 테스트. 규칙 테스트는 `Packages/Domain/Tests/`에 있다 |
| `Config/` | 빌드 설정 |
| `docs/` | 명세와 로드맵, App Store 제출 자료 |
| `site/` | 도움말과 개인정보처리방침 공개 페이지 |

## 만드는 방식

구현은 AI(Claude Code)가 하고, 무엇을 만들지 정하는 일과 검수는 사람이 합니다.

1. 화면과 규칙을 먼저 문서로 정합니다.
2. 규칙은 문서의 예시 표를 테스트로 옮긴 뒤 구현합니다.
3. 단계마다 PR 하나를 올립니다. 0~5단계는 사람이 확인한 뒤 머지했고, 6단계부터는 먼저 머지하고 출시하기 전에 한꺼번에 확인합니다.

## 문서

- [화면 명세](docs/screens.md): 화면별 동작과 입력 조건
- [규칙 명세](docs/rules.md): 반복, 미룸, 성적, 상장, 알림 계산과 예시
- [로드맵](docs/roadmap.md): 단계와 완료 기준
- [작업 규칙](CLAUDE.md): AI가 이 저장소에서 지킬 규칙

글꼴은 [Pretendard](https://github.com/orioncactus/pretendard)이고, 라이선스(SIL OFL 1.1)는 [OFL.txt](MomsNagging/Resources/Fonts/OFL.txt)에 있습니다.
