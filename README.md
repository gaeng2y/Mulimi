<p align="center">
  <img src="https://github.com/gaeng2y/Mulimi/blob/main/Images/app%20icon.png?raw=true" width="300" height="300">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-26.0%2B-0A84FF?style=for-the-badge&logo=apple&logoColor=white" alt="iOS 26.0+">
  <img src="https://img.shields.io/badge/watchOS-26.0%2B-111111?style=for-the-badge&logo=applewatch&logoColor=white" alt="watchOS 26.0+">
  <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=for-the-badge&logo=swift&logoColor=white" alt="Swift 6.0">
</p>
<p align="center">
  <img src="https://img.shields.io/badge/Clean_Architecture-MVVM-1A73E8?style=for-the-badge" alt="Clean Architecture + MVVM">
  <img src="https://img.shields.io/badge/Tuist-Modular_Project-00B4D8?style=for-the-badge" alt="Tuist">
  <img src="https://img.shields.io/badge/HealthKit-Source_of_Truth-D32F2F?style=for-the-badge" alt="HealthKit">
</p>
<p align="center">
  <img src="https://img.shields.io/badge/WidgetKit-Home_%26_Lock_Screen-0F766E?style=for-the-badge" alt="WidgetKit">
  <img src="https://img.shields.io/badge/Watch_App-MulimiWatch-374151?style=for-the-badge" alt="Watch App">
  <img src="https://img.shields.io/badge/PostHog-Analytics_%26_Error_Tracking-F54E00?style=for-the-badge&logo=posthog&logoColor=white" alt="PostHog">
</p>

## 물리미 (Mulimi)

- 앱스토어 링크: [링크](https://apps.apple.com/us/app/%EB%AC%BC%EB%A6%AC%EB%AF%B8/id6451200968)

물리미는 `HealthKit` 기반으로 수분 섭취를 기록하고, 목표량 관리, 루틴, 챌린지, 위젯, Apple Watch 앱까지 한 흐름으로 연결한 수분 트래커입니다.

## ✨ 주요 기능

- `HealthKit` 기반 수분 기록 및 오늘 섭취량 집계
- 로그인 후 `온보딩 -> 수분 알림 권한 게이트 -> HealthKit 권한 게이트 -> 메인 화면` 흐름
- 첫 안내일부터 7일간 기록 확인·루틴 저장·빠른 기록 방법 선택을 돕는 [스타터 플랜](Docs/product-specs/sign-in-onboarding-healthkit.md#seven-day-starter-plan-320)
- 일일 목표량 설정 및 AI 기반 목표량 추천
- 수분 기록 히스토리, 주간 리포트, 루틴 수행률 인사이트, 루틴 액션으로 연결되는 챌린지, 루틴 관리
- 홈 화면/잠금화면 위젯과 Apple Watch 앱 지원

## 🛠️ 기술 스택

- `Swift 6.0`, `SwiftUI`, `Swift Concurrency`
- `Tuist` 기반 모듈형 프로젝트
- `HealthKit`, `WidgetKit`, `AppIntents`
- 루틴 알림은 `AlarmKit`, 수분 리마인더는 `UserNotifications`
- `PostHog Analytics`, `PostHog Error Tracking`
- iOS는 `Swinject` 기반 의존성 주입, Watch는 별도 조립 루트에서 직접 주입

## 🏗️ 아키텍처

물리미는 `Clean Architecture + MVVM` 기준으로 레이어를 분리합니다.

- `App`
  - 앱 진입점, `ContentView`, 루트 조립
  - iOS 앱, 위젯, watch 앱 타깃 정의
  - 전역 내비게이션(`AppCoordinator`, `AppRoute`) 소유
- `Presentation`
  - SwiftUI View / ViewModel
  - 화면 상태, 포맷된 표시 모델, feature 소유 라우트 값
- `Domain`
  - Entity, UseCase, Repository 인터페이스
  - UI/로컬라이제이션 의존성이 없는 비즈니스 규칙
- `Data`
  - Repository 구현체, HealthKit/UserDefaults/iCloud KVS 연동
- `Features`
  - `Account`, `Hydration`, `Routine`, `Challenge`의 `Domain / Data / Presentation` 수직 모듈
  - `HydrationReminder`는 `Interface`, `Implement`, `Model`, `Testing` 네 프레임워크를 사용합니다. 유스케이스 구현, 데이터, 화면은 `Implement`의 하위 폴더입니다. 테스트 대역은 `HydrationReminderTesting`에 둡니다.
  - `WatchHydration`은 watchOS 전용 3개 레이어
- `Core`
  - `Analytics`, `Platform`, `CloudKit`, `HealthKit`, `Keychain` 시스템 인프라
  - 기능·UI를 소유하지 않는 `Mulimi*` 계약과 어댑터
- `Shared`
  - `Localization`, `DesignSystemFoundation`, `MulimiUISystem`, `Utils`
  - 디자인 시스템: `Presentation -> MulimiUISystem -> DesignSystemFoundation` ([공개 API·리소스](Docs/design-system.md))
  - `Persistence`·`PersistenceWatch`는 선언만 남은 미참조 타깃이며 현재 수분 기록 경로에서 사용하지 않음
- `Widget`
  - 홈 화면/잠금화면 위젯과 AppIntent

### 전체 구조도와 타깃 의존성

![Mulimi 앱·위젯·Watch와 기능 레이어의 주요 의존 방향](Docs/diagrams/mulimi-project-architecture.visual-check.2048x1320.light.png)

- [전체 구조 및 직접 의존성 목록](Docs/project-architecture-and-dependencies.md): 타깃별 의존성, 소스 위치, 검토 기준 커밋
- [인터랙티브 구조도 HTML](Docs/diagrams/mulimi-project-architecture.html): 내려받아 브라우저에서 열면 검색·확대·라이트/다크 전환 가능

그림은 주요 관계를 묶은 개요입니다. 실제 타깃 선언은 각 `Project.swift`, 구조 규칙은 [ARCHITECTURE.md](ARCHITECTURE.md)를 기준으로 합니다.

### 앱 흐름

```text
SignIn
  -> Onboarding
  -> HydrationReminderPermissionGate
  -> HealthKitPermissionGate
  -> ContentView
```

- 루트 내비게이션은 `ContentView`의 단일 `NavigationStack`에서 관리합니다.
- 탭 간 공용 이동은 `AppCoordinator`와 `AppRoute`로 처리합니다.
- 인증 상태는 `AccountPresentation`의 `AppSession`, 전역 라우팅은 `MulimiNavigation`의 `AppCoordinator`가 담당합니다.

## 💾 데이터/저장소 전략

| 항목 | 현재 원본 저장소 | 비고 |
|---|---|---|
| 수분 섭취 기록 | `HealthKit` | 앱/위젯/워치가 같은 수분 기록 기준을 봅니다. |
| 신체 정보(키/몸무게) | `HealthKit` | 추천 기능과 프로필 화면에서 사용합니다. |
| 목표 수분량 | `iCloud KVS` + App Group `UserDefaults` 미러 | 같은 Apple 계정 목표량 동기화용입니다. |
| `mainIcon` | App Group `UserDefaults` | 앱과 위젯이 같은 메인 심볼 설정을 공유합니다. |
| 온보딩 완료 여부 | `UserDefaults` | 로컬 상태입니다. |
| 루틴 | `UserDefaults`(JSON) | 현재는 로컬 저장 기반입니다. |
| 챌린지 배지 이력 | `UserDefaults`(JSON) | 완료 이력 표시용입니다. |

## 📁 프로젝트 구조

```text
Mulimi/
├── AGENTS.md
├── ARCHITECTURE.md
├── README.md
├── Project/
│   ├── App/
│   │   ├── Sources/
│   │   ├── Navigation/
│   │   ├── Watch/
│   │   └── DependencyInjection/
│   ├── Core/
│   │   ├── Analytics/
│   │   ├── Platform/
│   │   ├── CloudKit/
│   │   ├── HealthKit/
│   │   └── Keychain/
│   ├── Features/
│   │   ├── Account/
│   │   ├── Challenge/
│   │   ├── Hydration/
│   │   ├── HydrationReminder/
│   │   ├── Routine/
│   │   ├── WatchHydration/
│   │   └── TestSupport/         # 공용 Mock 소스, 독립 타깃 아님
│   ├── Widget/
│   │   ├── Sources/
│   │   └── Resources/
│   └── Shared/
│       ├── DesignSystemFoundation/
│       ├── MulimiUISystem/
│       ├── Localization/
│       ├── Persistence/
│       └── Utils/
├── Docs/
│   ├── index.md
│   ├── project-architecture-and-dependencies.md
│   ├── diagrams/              # 구조도 JSON·HTML·검증 캡처
│   ├── harness-engineering.md
│   ├── quality-gates.md
│   ├── documentation-maintenance.md
│   ├── security-privacy.md
│   ├── delivery-workflow.md
│   ├── product-specs/
│   ├── exec-plans/
│   └── skills/
├── Tuist/
├── XCConfig/
└── ci_scripts/
```

### 대표 모듈

- `Project/App`
  - `Mulimi`, `WidgetExtension`, `MulimiWatch`(단일 watchOS 앱), `MulimiNavigation`(전역 내비게이션)
- `Project/Core`
  - `Analytics`: `MulimiAnalytics`(분석 계약), `MulimiAnalyticsData`(PostHog 구현)
  - `Platform`: `MulimiPlatform`(`Bundle`·`WidgetCenter` 어댑터)
  - `CloudKit`: `MulimiCloudKit`(iCloud KVS+미러 저장소, iOS·watchOS)
  - `HealthKit`: `MulimiHealthKit`(HealthKit quantity 저장소, iOS·watchOS)
  - `Keychain`: `MulimiKeychain`(String 키 Keychain 저장소)
- `Project/Features/Account`, `Hydration`, `Routine`, `Challenge`
  - 각 기능의 `<Feature>Domain`, `<Feature>Data`, `<Feature>Presentation`
- `Project/Features/HydrationReminder`
  - `Interface`, `Model`, `Implement/{Domain,Data,Presentation}`, `Testing`에 코드를 둡니다. [타깃 이관표](Docs/project-architecture-and-dependencies.md#hydration-reminder-migration)
- `Project/Features/WatchHydration`
  - `WatchHydrationDomain`, `WatchHydrationData`, `WatchHydrationPresentation`
  - `HydrationServing`, `HydrationWriteResult`, `HydrationNextActionGuide` 소스를 앱 수분 기능과 공유해 별도 컴파일하며 `HydrationDomain` 타깃에는 의존하지 않음
- `Project/App/DependencyInjection`
  - `DependencyInjection`, `DependencyInjectionPreview`, `DependencyInjectionTesting`, `WatchDependencyInjection`

## 🚀 시작하기

### 권장: Makefile 사용

```bash
mise install
mise exec -- tuist auth login
make setup TEAM_ID=YOUR_APPLE_DEVELOPER_TEAM_ID
```

이 명령은 아래 작업을 순서대로 수행합니다.

1. `XCConfig/Secrets.xcconfig` 생성
2. `tuist install`
3. Xcode Cache 서비스 준비와 `tuist generate`
4. `git hooks` 경로 설정

### 수동 설정

1. 저장소 복제

```bash
git clone https://github.com/gaeng2y/Mulimi.git
cd Mulimi
```

2. Tuist 설치

```bash
curl https://mise.run | sh
mise install tuist
```

3. 팀 및 분석 설정

- `XCConfig/Secrets.xcconfig.template`를 복사해 `XCConfig/Secrets.xcconfig` 생성
- `DEVELOPMENT_TEAM` 값을 본인 Apple Developer Team ID로 설정
- PostHog 이벤트를 검증하려면 `POSTHOG_PROJECT_TOKEN`과 `POSTHOG_HOST`를 설정
- 유효한 PostHog 설정이 없는 로컬·Debug 빌드는 `NoOpAnalyticsRepository`로 동작
- Xcode Cloud Release archive는 시작 전에 PostHog 필수 설정을 검증

4. 의존성 설치 및 프로젝트 생성

```bash
tuist install
tuist auth login
make generate
```

5. 생성된 `Mulimi.xcworkspace`를 Xcode에서 엽니다.

### 개발용 명령

```bash
make hooks
make lint
make lint-fix
make arch-check
make verify
```

`make verify`는 SwiftLint와 UI 모듈을 포함한 아키텍처 경계 검사를 실행합니다. 테스트·앱 빌드·문서 링크·구조도 검증은 [변경 유형별 품질 게이트](Docs/quality-gates.md)를 따라 별도로 확인합니다.

에이전트는 `mulimi-verify`로 시뮬레이터 재현·수정 전후 증거를 남기고, `mulimi-blast-radius`로 변경 영향을, `mulimi-architect`로 인터페이스·레이어 설계를 확인합니다. [프로젝트 스킬과 적용 기준](Docs/harness-engineering.md#선별한-에이전트-절차)을 따릅니다.

작업 시작부터 검증·PR·머지 후 정리까지는 [하네스 운영 구조도](Docs/harness-engineering.md#operating-map)에서 근거 파일과 함께 볼 수 있습니다.

### Tuist Builds와 캐시

Builds 수집, Xcode Cache, 원격 Module Cache를 기본으로 사용합니다. `make generate`는 캐시 서비스를 준비하며, 기본 모듈 캐시 프로필은 앱 소스를 유지하는 `only-external`입니다.

```sh
make tuist-cache
make generate
```

인증 없이 생성할 때는 `TUIST_MULIMI_CLOUD_ENABLED=0 make generate`를 사용합니다. 내부 모듈 캐시, CLI 빌드 기록, CI 인증은 [Tuist Builds와 캐시](Docs/tuist-builds-and-cache.md)를 참고하세요.

### Tuist Preview 공유

기존 Tuist 프로젝트 `gaeng2y/mulimi`에 Debug 시뮬레이터 빌드를 공유합니다. Tuist 버전은 `.mise.toml`에서 고정합니다.

```bash
mise install
mise exec -- tuist auth login
make preview-share
```

업로드 없이 빌드만 확인하려면 `make preview-build`를 실행합니다. 공유 결과의 URL로 `tuist run <preview-url>`을 실행할 수 있습니다. GitHub 연결과 PR 자동 공유는 [Tuist Previews 사용 방법](Docs/tuist-previews.md)을 참고하세요.

### 코드 지식 그래프

저장소에는 Codex용 Graphify 스킬과 공유 지식 그래프가 포함됩니다.

```bash
uv tool install graphifyy
graphify query "LogWaterAppIntent DrinkWaterUseCase"
```

Codex에서는 `$graphify`로 그래프를 생성하거나 조회할 수 있습니다. 분석 범위는 `.graphifyignore`, 공유 산출물은 `graphify-out/`에서 관리합니다.

CLI 조회에는 실제 심볼·문서 이름을 사용합니다. Codex 스킬은 질문을 그래프에 있는 어휘로 확장해 조회합니다.

공유 그래프와 라벨 정보는 Git으로 관리하고, `graphify-out/`의 HTML·캐시·날짜별 백업·세션 기록은 로컬에만 둡니다. 배포용 구조도인 `Docs/diagrams/`와는 관리 범위가 다릅니다. 자세한 구분은 [Graphify 산출물 관리](Docs/harness-engineering.md#graphify-artifacts)와 [구조도 산출물 관리](Docs/harness-engineering.md#architecture-artifacts)를 따릅니다.

## 📖 문서 읽기 순서

처음 저장소에 들어오거나 큰 구조 변경을 시작할 때는 아래 순서를 권장합니다.

1. `AGENTS.md`
2. `README.md`
3. `ARCHITECTURE.md`
4. `Docs/index.md`
5. 작업 대상 이슈
6. 브랜치/PR 기준이 필요하면 `Docs/delivery-workflow.md`
7. 관련 도메인 문서 또는 `Docs/product-specs/`
8. 관련 `Docs/skills/`
9. 수정 대상 모듈의 `Project.swift`와 실제 구현

## ✅ 개발 환경 메모

- `iOS 26.0+`, `watchOS 26.0+` 타깃을 사용합니다.
- iOS 26 SDK가 포함된 Xcode가 필요합니다.
- 일부 기능은 `HealthKit`, `iCloud`, `Apple Watch`, `WidgetKit` capability 설정이 필요합니다.

## 📚 문서

- [문서 허브](Docs/index.md)
- [하네스 엔지니어링 구조](Docs/harness-engineering.md)
- [품질 게이트](Docs/quality-gates.md)
- [문서 유지보수 규칙](Docs/documentation-maintenance.md)
- [보안/개인정보 운영 기준](Docs/security-privacy.md)
- [이슈/PR 전달 흐름](Docs/delivery-workflow.md)
- [아키텍처 SSOT](ARCHITECTURE.md)
- [전체 구조도·타깃 의존성](Docs/project-architecture-and-dependencies.md)
- [제품 스펙 인덱스](Docs/product-specs/index.md)
- [실행 계획 템플릿](Docs/exec-plans/template.md)
- [실행 계획 / 기술 부채](Docs/exec-plans/tech-debt-tracker.md)
- [구현 체크리스트 모음](Docs/skills/)
- [프로필 정보 구조](Docs/profile-information-architecture.md)
- [개인화 챌린지 전략](Docs/personalized-challenge-strategy.md)
- [챌린지 상태 모델](Docs/challenge-state-model.md)
- [Xcode Cloud Release Build](Docs/xcode-cloud-release-build.md)
