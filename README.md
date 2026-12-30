<p align="center">
  <a href="https://apps.apple.com/kr/app/id1614134886">
    <img src="docs/readme/banner.png" alt="엄마의 잔소리. 할일을 미루면 잔소리하고, 해내면 칭찬해 주는 습관 앱" width="100%">
  </a>
</p>

<h3 align="center">엄마 말투로 습관과 할 일을 챙겨 주는 iOS 앱</h3>

<p align="center">
  2022년 팀으로 출시했던 앱을, 2026년에 서버 없이 처음부터 다시 만들었습니다.
</p>

<p align="center">
  <a href="https://apps.apple.com/kr/app/id1614134886"><img src="https://img.shields.io/badge/App_Store-2.0.0-F43E51?logo=appstore&logoColor=white" alt="App Store에서 2.0.0 받기"></a>
  <a href="https://github.com/SuniDev/momsnagging-v2-ios/actions/workflows/test.yml"><img src="https://github.com/SuniDev/momsnagging-v2-ios/actions/workflows/test.yml/badge.svg?branch=main" alt="테스트 상태"></a>
  <img src="https://img.shields.io/badge/iOS-26+-000000?logo=apple&logoColor=white" alt="iOS 26 이상">
  <img src="https://img.shields.io/badge/Swift-6.2-F05138?logo=swift&logoColor=white" alt="Swift 6.2">
  <img src="https://img.shields.io/badge/외부_라이브러리-0개-2EA44F" alt="외부 라이브러리 0개">
</p>

<p align="center">
  <a href="https://apps.apple.com/kr/app/id1614134886"><b>App Store</b></a> ·
  <a href="https://sunidev.github.io/momsnagging-v2-ios/"><b>도움말</b></a> ·
  <a href="#주요-기능"><b>주요 기능</b></a> ·
  <a href="#v1에서-v2로"><b>v1에서 v2로</b></a> ·
  <a href="#기술적으로-푼-문제"><b>기술적으로 푼 문제</b></a> ·
  <a href="#구조"><b>구조</b></a>
</p>

<br>

## 주요 기능

<table>
  <tr>
    <td width="20%"><img src="docs/readme/screens/1-nagging.png" alt="알림을 길게 눌러 완료나 미룸을 고르는 화면"></td>
    <td width="20%"><img src="docs/readme/screens/2-home.png" alt="오늘의 습관과 할 일 목록"></td>
    <td width="20%"><img src="docs/readme/screens/3-report.png" alt="하루 수행률을 엄마 표정으로 보여주는 달력"></td>
    <td width="20%"><img src="docs/readme/screens/4-grade.png" alt="지난주 성적표에서 수를 받은 화면"></td>
    <td width="20%"><img src="docs/readme/screens/5-personality.png" alt="엄마 성격 세 가지를 고르는 화면"></td>
  </tr>
</table>

- **알림에서 바로 끝내기:** 잔소리 알림을 길게 누르면 앱을 열지 않고 완료하거나 미룰 수 있습니다.
- **습관과 할 일을 한 곳에:** 요일을 정하거나 "일주일에 3번"처럼 횟수로 정합니다. 추천 습관 60개도 있습니다.

### 월요일마다 받는 성적표

하루 수행률은 달력에 엄마 표정으로 남고, 한 주 평균은 수·우·미·양·가로 받습니다.

<img src="docs/readme/grades.png" alt="한 주 평균이 90 이상이면 수, 70 이상이면 우, 50 이상이면 미, 30 이상이면 양, 30 미만이면 가. 수를 5개, 10개, 30개, 50개 모으면 우리동네, 우리나라, 지구, 우주 엄친딸 상장을 받는다" width="100%">

### 내 마음대로 고르는 엄마 성격

같은 상황에도 말투가 달라집니다.

<img src="docs/readme/voices.png" alt="다정한 엄마: 딸, 오늘 밥은 잘 챙겨 먹었어~? 우리 딸, 정말 잘했어~! / 냉정한 엄마: 딸, 밥은 먹었니. 했구나. 수고했다. / 화가 많은 엄마: 딸, 엄마가 밥 먹으라고 했어 안 했어!!! 이렇게 잘하면서 왜 미뤘어!!!" width="100%">

## v1에서 v2로

<img src="docs/readme/chart.png" alt="App Store 인기 차트 무료 앱 182위에 오른 엄마의 잔소리 v1" width="100%">

**v1 (2022)** 은 사이드 프로젝트 Fun.D 7기에서 12명이 함께 만들어 출시했고, App Store 인기 차트(무료 앱) 182위까지 올랐습니다. 저는 앱과 웹 프론트엔드 개발자로 이루어진 **Front 팀의 리드**였고, **iOS 개발**은 저를 포함해 2명이 함께 했습니다. 하지만 로그인과 서버가 있어야 동작하는 앱이라, 서버 운영이 끝나자 앱도 함께 멈췄습니다.

**v2 (2026)** 의 목표는 **서버가 없어도 멈추지 않는 앱**입니다. 화면과 그림은 v1을 이어받고, 코드는 한 줄도 가져오지 않고 혼자 새로 만들었습니다.

<img src="docs/readme/compare.png" alt="v1과 v2 비교. 아래 표와 같은 내용" width="100%">

<details>
<summary>표로 보기</summary>

| | v1 | v2 |
|---|---|---|
| 시작 | 소셜 로그인, ID 설정 | 로그인 없이 바로 시작 |
| 데이터 | 서버 | 기기 안 (SwiftData) |
| 잔소리 알림 | 서버 푸시 | 기기가 예약하는 로컬 알림 |
| 화면 | UIKit, SnapKit | SwiftUI, Observation |
| 비동기 | RxSwift | Swift Concurrency (Swift 6 모드) |
| 외부 라이브러리 | 약 20개 | 0개 |
| 테스트 | 없음 | 235개, PR마다 자동 실행 |

</details>

## 기술적으로 푼 문제

### 1. 다 지켰는데 `양`을 받던 성적

<img src="docs/readme/fix-grade.png" alt="주 3회 습관을 월, 수, 금에 다 지킨 한 주. v1은 나머지 나흘을 0%로 세어 평균 42.9%로 양, v2는 나머지 나흘을 빼고 세어 평균 100%로 수" width="100%">

v2는 **그날 안 하면 목표를 채울 수 없게 되는 날만** 못 한 날로 셉니다. ([R7](docs/rules.md#r7-하루-수행률))

### 2. 서버 푸시 없이 64개 안에서 알림 이어 가기

<img src="docs/readme/fix-slots.png" alt="예약할 수 있는 알림 자리 64개 중 11개는 고정 알림, 50개는 가까운 일정부터 쓰고 3개는 비워 둔다" width="100%">

iOS는 앱 하나에 예약 알림을 64개까지만 유지합니다. 정기 잔소리와 주간 평가 같은 고정 알림부터 자리를 잡고, 일정이 바뀌거나 앱을 열 때마다 다시 맞춥니다. 도중에 앱이 꺼져도 알림이 사라지지 않도록 **필요 없어진 것만** 지웁니다. ([R16](docs/rules.md#r16-예약-개수), [NaggingKeeper](MomsNagging/Nagging/NaggingKeeper.swift))

### 3. 어제 온 알림에서 누른 `미룸`

<img src="docs/readme/fix-button.png" alt="어제 온 할 일 알림에서 오늘 미룸을 누르면, 어제 할 일은 미룸이 되고 오늘 할 일이 새로 생긴다" width="100%">

언제 누르든 **그 알림의 날짜**로 처리합니다. 그 사이 일정이 바뀌어 할 수 없게 됐으면, 조용히 넘기지 않고 까닭을 알립니다. ([R17](docs/rules.md#r17-일정-알림의-버튼))

### 4. 잠금을 풀기 전에 켜진 앱

<img src="docs/readme/fix-unlock.png" alt="잠금을 풀기 전에는 저장 파일을 읽을 수 없다. 기록을 지우거나 새로 만들지 않고 기다렸다가, 잠금을 푼 뒤 다시 연다" width="100%">

재부팅한 뒤 첫 잠금 해제 전에 앱이 뒤에서 켜져도 오류 화면에 갇히지 않습니다. ([StoreLoader](MomsNagging/App/AppStores.swift))

## 구조

<img src="docs/readme/architecture.png" alt="Features는 Stores를, Stores는 Repository 프로토콜을 거쳐 SwiftData를 쓴다. NaggingKeeper는 Stores를 읽어 UserNotifications에 알림을 예약한다. 앱의 계산은 모두 Domain 패키지가 맡고, 규칙 테스트는 157개다" width="100%">

계산 규칙을 따로 떼어 두어서, 규칙 테스트 157개가 시뮬레이터 없이 1초 안팎에 끝납니다.

| 영역 | 사용 기술 |
|---|---|
| 화면 | SwiftUI, Observation |
| 저장 | SwiftData (나중에 iCloud 동기화를 붙일 수 있는 모델) |
| 알림 | UserNotifications, BackgroundTasks |
| 동시성 | Swift Concurrency, Swift 6 언어 모드 |
| 테스트와 자동화 | Swift Testing, GitHub Actions, GitHub Pages |

<details>
<summary><b>폴더 구조</b></summary>

| 폴더 | 내용 |
|---|---|
| `MomsNagging/Features/` | 앱 화면 |
| `MomsNagging/Nagging/` | 알림 예약과 엄마 성격별 잔소리 문구 |
| `MomsNagging/DesignSystem/` | 색, 글꼴, 말풍선, 버튼 |
| `MomsNagging/Storage/` | SwiftData 저장. 화면은 프로토콜로만 쓴다 |
| `Packages/Domain/` | 날짜, 반복, 성적 같은 계산 규칙과 테스트 |
| `MomsNaggingTests/` | 앱 테스트 |
| `Config/` | 빌드 설정 |
| `docs/` | 명세와 로드맵, App Store 제출 자료 |
| `site/` | 도움말과 개인정보처리방침 공개 페이지 |

</details>

## AI와 함께 만드는 방식

구현은 AI(Claude Code)가 하고, 무엇을 만들지 정하는 일과 검수는 사람이 합니다. 위의 성적 규칙을 예로 들면 이렇습니다.

<img src="docs/readme/workflow.png" alt="1 명세: 주 3회 습관을 월, 수, 금에 완료하면 평균 100, 수. 2 테스트: 예시를 그대로 테스트로 옮긴다. 3 구현: 그날 안 하면 목표를 못 채우는 날인지 계산한다" width="100%">

- **명세가 기준입니다.** 규칙 17개(R1~R17)를 먼저 문서로 정했고, 테스트 이름에 규칙 번호를 넣어 추적합니다.
- **단계마다 PR 하나입니다.** [PR](https://github.com/SuniDev/momsnagging-v2-ios/pulls?q=is%3Apr+is%3Amerged)마다 화면 캡처, 직접 확인할 것, 확인하지 못한 것을 적습니다.

0~5단계는 사람이 확인한 뒤 머지했고, 6단계부터는 먼저 머지한 뒤 출시 전 점검에서 찾은 오류를 따로 고쳤습니다. ([#12](https://github.com/SuniDev/momsnagging-v2-ios/pull/12), [#13](https://github.com/SuniDev/momsnagging-v2-ios/pull/13))

> [화면 명세](docs/screens.md) · [규칙 명세](docs/rules.md) · [로드맵](docs/roadmap.md) · [AI 작업 규칙](CLAUDE.md)

## 실행하기

Xcode 26.2에서 `MomsNagging.xcodeproj`를 열고 시뮬레이터에서 실행합니다. 따로 설치할 것은 없습니다.

```bash
git clone https://github.com/SuniDev/momsnagging-v2-ios.git
cd momsnagging-v2-ios
swift test --package-path Packages/Domain   # 규칙 테스트
open MomsNagging.xcodeproj
```

<details>
<summary><b>실제 기기에서 실행하기, 예시 데이터 넣기</b></summary>

<br>

실제 기기에서 실행하려면 `Config/Local.xcconfig` 파일을 만들고 본인 팀 ID를 적습니다. 이 파일은 저장소에 올라가지 않습니다.

```
DEVELOPMENT_TEAM = 팀ID
```

디버그 빌드의 마이 탭에는 `개발용` 메뉴가 있습니다.

- `예시 일정 넣기`: 여러 상태의 일정을 한 번에 봅니다.
- `6주 전에 시작한 것으로 하기`: 앱을 다시 열면 주간 평가와 상장, 성적표를 볼 수 있습니다.
- `예약된 알림`: 앞으로 올 알림을 봅니다.
- `색 · 글꼴 · 그림`: 앱에 쓴 디자인 요소를 모두 봅니다.

</details>

## 만든 사람들

- **v2 (2026):** [SuniDev](https://github.com/SuniDev). 팀 활동이 끝난 뒤 혼자 만들었습니다.
- **v1 (2022):** Fun.D 7기 팀 JASIK, 12명 ([팀 GitHub](https://github.com/Moms-Nagging-Org))

앱의 기획과 캐릭터, 그림은 2022년에 v1 팀이 함께 만들었습니다. 캐릭터와 그림은 다른 곳에 가져다 쓰지 말아 주세요.

v1을 함께 만드셨다면 [suniapps919@gmail.com](mailto:suniapps919@gmail.com)으로 연락 주세요. 이름 표기나 그림 사용에 대한 의견을 반영하겠습니다.

글꼴은 [Pretendard](https://github.com/orioncactus/pretendard)이고 [SIL OFL 1.1](MomsNagging/Resources/Fonts/OFL.txt)을 따릅니다.
