# 프로젝트 전체 구조와 의존성

Mulimi **2.8.0 (39)**의 전체 모듈의 역할별 타깃 이관을 반영했다. 표와 구조도는 2026-12-09에 확인한 [이관 커밋 `17f42c9`](https://github.com/gaeng2y/Mulimi/commit/17f42c932e44cc5d37d568f20b36728d12d20c53)을 기준으로 한다.

[전체 구조도 열기](diagrams/mulimi-project-architecture.html) · [다이어그램 원본 JSON](diagrams/mulimi-project-architecture.json) · [라이트·다크 화면 검증](diagrams/mulimi-project-architecture.visual-check.html)

## 이관 범위와 소유권

<a id="hydration-reminder-migration"></a>

| 모듈 | 이전 타깃 또는 소스 | 현재 타깃 접미사 |
| --- | --- | --- |
| Account, Hydration, Routine, Challenge, WatchHydration | Domain, Data, Presentation 및 공용 테스트 소스 | Interface · Implement · Model · Testing |
| HydrationReminder | 역할별 프레임워크 | Interface · Implement · Model · Testing |
| MulimiAnalytics | MulimiAnalytics, MulimiAnalyticsData, 공용 분석 Mock | Interface · Implement · Model · Testing |
| MulimiHealthKit | MulimiHealthKit | Interface · Implement · Model |
| MulimiCloudKit, MulimiKeychain, MulimiPlatform | 각 단일 인프라 프레임워크 | Interface · Implement |
| Localization, Utils, MulimiUISystem, DesignSystemFoundation | 각 단일 공유 프레임워크 | Implement |
| Persistence, PersistenceWatch | 미참조 SwiftData 어댑터 두 개 | Implement (iOS와 watchOS에서 같은 소스 컴파일) |
| MulimiNavigation | 라우트, 스택·시트 계약 및 코디네이터 | Model · Interface · Implement |
| DependencyInjection | 제품, Preview, Testing | Implement · Model · Testing (프리뷰 포함) |
| WatchDependencyInjection | Watch 조립 | Implement |
| Mulimi, WidgetExtension, MulimiWatch | 앱 및 확장 실행 타깃 | 기존 이름·실행 경계 유지 |

모든 기능에서 Model은 값 타입, Interface는 공개 프로토콜, Implement는 도메인 정책·저장 어댑터·화면, Testing은 대역을 소유한다. 테스트 번들은 `Testing/Tests`를 별도로 컴파일하며 제품에 포함되지 않는다. Core·Shared·App 지원 모듈에는 소스가 있는 역할만 둔다.

## 실행·공유 경계

- **앱과 위젯.** iOS 앱과 위젯은 같은 LogWaterAppIntent 소스를 사용한다. DI가 수분 기록 UseCase와 HealthKit 어댑터를 연결한다. 위젯 본문은 앱의 첫 섭취 탭을 연다.
- **여러 기능의 화면.** 프로필·설정 화면은 Account, Hydration, Routine 상태를 함께 사용하므로 iOS 조립 모듈이 세 기능을 연결한다. Challenge와 Routine의 요일·시각 표시는 공용 Localization 구현이 담당한다.
- **Watch.** WatchHydrationModel은 iOS 수분 모델의 HydrationServing, HydrationNextActionGuide, HydrationWriteResult를 같은 소스 파일에서 별도로 컴파일한다. WatchDependencyInjectionImplement가 Watch 저장소와 UseCase를 조립한다.
- **저장 계약.** 수분 기록의 원본은 HealthKit이며 목표량은 iCloud KVS와 App Group 미러를 사용한다. 테스트 대역과 미참조 SwiftData 타깃은 제품 의존 그래프에 포함되지 않는다.
- **공용 리소스.** 앱·위젯의 번역은 LocalizationImplement, 테마 색상·브랜드 자원은 MulimiUISystemImplement가 소유한다. 두 타깃 모두 기존 번들 ID를 사용한다.

## 전체 타깃 직접 의존 목록

18개 manifest에 타깃 61개(단위 테스트 8개), 직접 의존 227개(내부 224개, 외부 3개)가 있다. 아래 표는 Tuist의 명시적인 선언을 센다.

### App — 10개

| 타깃 (선언 위치) | 직접 의존 |
| --- | --- |
| [DependencyInjectionImplement](../Project/App/DependencyInjection/Project.swift#L29) | `AccountImplement`, `AccountInterface`, `AccountModel`, `ChallengeImplement`, `ChallengeInterface`, `HydrationImplement`, `HydrationInterface`, `HydrationModel`, `HydrationReminderImplement`, `HydrationReminderInterface`, `LocalizationImplement`, `MulimiAnalyticsImplement`, `MulimiAnalyticsInterface`, `MulimiNavigationImplement`, `MulimiPlatformImplement`, `MulimiPlatformInterface`, `RoutineImplement`, `RoutineInterface`, `UtilsImplement`, `Swinject` |
| [DependencyInjectionModel](../Project/App/DependencyInjection/Project.swift#L65) | 없음 |
| [DependencyInjectionTesting](../Project/App/DependencyInjection/Project.swift#L73) | `DependencyInjectionImplement`, `DependencyInjectionModel`, `AccountImplement`, `AccountInterface`, `AccountModel`, `ChallengeImplement`, `ChallengeInterface`, `ChallengeModel`, `HydrationImplement`, `HydrationInterface`, `HydrationModel`, `HydrationReminderImplement`, `HydrationReminderInterface`, `HydrationReminderTesting`, `MulimiNavigationImplement`, `MulimiPlatformImplement`, `MulimiPlatformInterface`, `RoutineImplement`, `RoutineInterface`, `RoutineModel`, `Swinject` |
| [WatchDependencyInjectionImplement](../Project/App/DependencyInjection/Project.swift#L113) | `WatchHydrationImplement` |
| [Mulimi](../Project/App/Project.swift#L36) | `MulimiNavigationImplement`, `MulimiNavigationModel`, `MulimiWatch`, `WidgetExtension`, `AccountImplement`, `AccountInterface`, `AccountModel`, `ChallengeImplement`, `DependencyInjectionImplement`, `HydrationImplement`, `HydrationInterface`, `HydrationModel`, `HydrationReminderImplement`, `LocalizationImplement`, `MulimiAnalyticsInterface`, `MulimiAnalyticsModel`, `RoutineImplement` |
| [WidgetExtension](../Project/App/Project.swift#L103) | `AccountInterface`, `AccountModel`, `DependencyInjectionImplement`, `HydrationInterface`, `HydrationModel`, `LocalizationImplement`, `MulimiAnalyticsInterface`, `UtilsImplement` |
| [MulimiNavigationModel](../Project/App/Project.swift#L143) | `RoutineModel` |
| [MulimiNavigationInterface](../Project/App/Project.swift#L165) | `MulimiNavigationModel` |
| [MulimiNavigationImplement](../Project/App/Project.swift#L187) | `MulimiNavigationInterface`, `MulimiNavigationModel` |
| [MulimiWatch](../Project/App/Project.swift#L233) | `WatchDependencyInjectionImplement` |

### Core — 13개

| 타깃 (선언 위치) | 직접 의존 |
| --- | --- |
| [MulimiAnalyticsImplement](../Project/Core/Analytics/Project.swift#L19) | `MulimiAnalyticsInterface`, `MulimiAnalyticsModel`, `PostHog` |
| [MulimiAnalyticsModel](../Project/Core/Analytics/Project.swift#L37) | 없음 |
| [MulimiAnalyticsInterface](../Project/Core/Analytics/Project.swift#L45) | `MulimiAnalyticsModel` |
| [MulimiAnalyticsTesting](../Project/Core/Analytics/Project.swift#L56) | `MulimiAnalyticsInterface`, `MulimiAnalyticsModel` |
| [MulimiCloudKitInterface](../Project/Core/CloudKit/Project.swift#L19) | 없음 |
| [MulimiCloudKitImplement](../Project/Core/CloudKit/Project.swift#L27) | `MulimiCloudKitInterface` |
| [MulimiHealthKitModel](../Project/Core/HealthKit/Project.swift#L19) | 없음 |
| [MulimiHealthKitInterface](../Project/Core/HealthKit/Project.swift#L27) | `MulimiHealthKitModel` |
| [MulimiHealthKitImplement](../Project/Core/HealthKit/Project.swift#L38) | `MulimiHealthKitInterface`, `MulimiHealthKitModel` |
| [MulimiKeychainInterface](../Project/Core/Keychain/Project.swift#L19) | 없음 |
| [MulimiKeychainImplement](../Project/Core/Keychain/Project.swift#L27) | `MulimiKeychainInterface` |
| [MulimiPlatformInterface](../Project/Core/Platform/Project.swift#L19) | 없음 |
| [MulimiPlatformImplement](../Project/Core/Platform/Project.swift#L27) | `MulimiPlatformInterface` |

### Features — 24개

| 타깃 (선언 위치) | 직접 의존 |
| --- | --- |
| [AccountModel](../Project/Features/Account/Project.swift#L19) | 없음 |
| [AccountInterface](../Project/Features/Account/Project.swift#L27) | `AccountModel` |
| [AccountImplement](../Project/Features/Account/Project.swift#L38) | `AccountInterface`, `AccountModel`, `HydrationReminderInterface`, `LocalizationImplement`, `MulimiAnalyticsInterface`, `MulimiCloudKitImplement`, `MulimiCloudKitInterface`, `MulimiKeychainImplement`, `MulimiKeychainInterface`, `MulimiPlatformInterface`, `RoutineInterface`, `UtilsImplement` |
| [AccountTesting](../Project/Features/Account/Project.swift#L63) | `AccountInterface`, `AccountModel` |
| [ChallengeModel](../Project/Features/Challenge/Project.swift#L19) | `RoutineModel` |
| [ChallengeInterface](../Project/Features/Challenge/Project.swift#L30) | `ChallengeModel`, `HydrationModel` |
| [ChallengeImplement](../Project/Features/Challenge/Project.swift#L42) | `ChallengeInterface`, `ChallengeModel`, `HydrationInterface`, `HydrationModel`, `LocalizationImplement`, `MulimiAnalyticsInterface`, `MulimiUISystemImplement`, `RoutineInterface`, `RoutineModel`, `UtilsImplement` |
| [ChallengeTesting](../Project/Features/Challenge/Project.swift#L62) | `ChallengeInterface`, `ChallengeModel`, `HydrationModel` |
| [HydrationModel](../Project/Features/Hydration/Project.swift#L19) | 없음 |
| [HydrationInterface](../Project/Features/Hydration/Project.swift#L27) | `HydrationModel` |
| [HydrationImplement](../Project/Features/Hydration/Project.swift#L38) | `HydrationInterface`, `HydrationModel`, `AccountInterface`, `AccountModel`, `LocalizationImplement`, `MulimiAnalyticsInterface`, `MulimiAnalyticsModel`, `MulimiHealthKitImplement`, `MulimiHealthKitInterface`, `MulimiHealthKitModel`, `MulimiPlatformImplement`, `MulimiPlatformInterface`, `MulimiUISystemImplement`, `RoutineInterface`, `RoutineModel`, `UtilsImplement` |
| [HydrationTesting](../Project/Features/Hydration/Project.swift#L64) | `HydrationInterface`, `HydrationModel` |
| [HydrationReminderModel](../Project/Features/HydrationReminder/Project.swift#L22) | 없음 |
| [HydrationReminderInterface](../Project/Features/HydrationReminder/Project.swift#L30) | `HydrationReminderModel` |
| [HydrationReminderImplement](../Project/Features/HydrationReminder/Project.swift#L41) | `HydrationReminderInterface`, `HydrationReminderModel`, `LocalizationImplement`, `MulimiAnalyticsInterface`, `MulimiAnalyticsModel`, `UtilsImplement` |
| [HydrationReminderTesting](../Project/Features/HydrationReminder/Project.swift#L57) | `HydrationReminderInterface`, `HydrationReminderModel` |
| [RoutineModel](../Project/Features/Routine/Project.swift#L19) | `HydrationModel` |
| [RoutineInterface](../Project/Features/Routine/Project.swift#L30) | `RoutineModel`, `HydrationModel` |
| [RoutineImplement](../Project/Features/Routine/Project.swift#L42) | `RoutineInterface`, `RoutineModel`, `AccountInterface`, `HydrationInterface`, `HydrationModel`, `LocalizationImplement`, `MulimiAnalyticsInterface`, `UtilsImplement` |
| [RoutineTesting](../Project/Features/Routine/Project.swift#L60) | `RoutineInterface`, `RoutineModel` |
| [WatchHydrationModel](../Project/Features/WatchHydration/Project.swift#L19) | 없음 |
| [WatchHydrationInterface](../Project/Features/WatchHydration/Project.swift#L32) | `WatchHydrationModel` |
| [WatchHydrationImplement](../Project/Features/WatchHydration/Project.swift#L43) | `WatchHydrationInterface`, `WatchHydrationModel`, `MulimiCloudKitImplement`, `MulimiCloudKitInterface`, `MulimiHealthKitImplement`, `MulimiHealthKitInterface`, `MulimiHealthKitModel` |
| [WatchHydrationTesting](../Project/Features/WatchHydration/Project.swift#L60) | `WatchHydrationInterface`, `WatchHydrationModel` |

### Shared — 6개

| 타깃 (선언 위치) | 직접 의존 |
| --- | --- |
| [DesignSystemFoundationImplement](../Project/Shared/DesignSystemFoundation/Project.swift#L29) | 없음 |
| [LocalizationImplement](../Project/Shared/Localization/Project.swift#L23) | 없음 |
| [MulimiUISystemImplement](../Project/Shared/MulimiUISystem/Project.swift#L29) | `DesignSystemFoundationImplement` |
| [PersistenceImplement](../Project/Shared/Persistence/Project.swift#L29) | 없음 |
| [PersistenceWatchImplement](../Project/Shared/Persistence/Project.swift#L37) | 없음 |
| [UtilsImplement](../Project/Shared/Utils/Project.swift#L29) | 없음 |

### Tests — 8개

| 타깃 (선언 위치) | 직접 의존 |
| --- | --- |
| [MulimiNavigationImplementTests](../Project/App/Project.swift#L210) | `MulimiNavigationImplement`, `MulimiNavigationModel` |
| [AccountImplementTests](../Project/Features/Account/Project.swift#L75) | `AccountImplement`, `AccountInterface`, `AccountModel`, `AccountTesting`, `HydrationReminderTesting`, `MulimiAnalyticsTesting`, `MulimiPlatformImplement`, `MulimiPlatformInterface`, `RoutineInterface`, `RoutineModel` |
| [ChallengeImplementTests](../Project/Features/Challenge/Project.swift#L75) | `ChallengeImplement`, `ChallengeInterface`, `ChallengeModel`, `ChallengeTesting`, `HydrationModel`, `HydrationTesting`, `LocalizationImplement`, `RoutineImplement`, `RoutineModel`, `RoutineTesting` |
| [HydrationImplementTests](../Project/Features/Hydration/Project.swift#L76) | `HydrationImplement`, `HydrationInterface`, `HydrationModel`, `HydrationTesting`, `AccountTesting`, `LocalizationImplement`, `MulimiAnalyticsModel`, `MulimiAnalyticsTesting`, `MulimiPlatformImplement`, `MulimiPlatformInterface`, `RoutineInterface`, `RoutineModel`, `RoutineTesting` |
| [HydrationReminderImplementTests](../Project/Features/HydrationReminder/Project.swift#L69) | `HydrationReminderImplement`, `HydrationReminderInterface`, `HydrationReminderModel`, `HydrationReminderTesting`, `LocalizationImplement`, `MulimiAnalyticsTesting` |
| [RoutineImplementTests](../Project/Features/Routine/Project.swift#L72) | `RoutineImplement`, `RoutineInterface`, `RoutineModel`, `RoutineTesting`, `AccountInterface`, `AccountModel`, `AccountTesting`, `HydrationInterface`, `HydrationModel`, `HydrationTesting`, `LocalizationImplement` |
| [WatchHydrationImplementTests](../Project/Features/WatchHydration/Project.swift#L72) | `WatchHydrationImplement`, `WatchHydrationInterface`, `WatchHydrationModel`, `WatchHydrationTesting`, `MulimiHealthKitImplement`, `MulimiHealthKitInterface`, `MulimiHealthKitModel` |
| [MulimiUISystemImplementTests](../Project/Shared/MulimiUISystem/Project.swift#L45) | `MulimiUISystemImplement` |

## 검증과 갱신

이 목록은 `Project/**/Project.swift`의 타깃 선언 및 `.target / .project / .external` 직접 의존을 대조했다. 타깃 이름 중복·누락과 알 수 없는 내부 참조가 없으며, 선언된 내부 타깃 그래프에는 순환이 없다. 테스트 목록은 manifest의 `.unitTests` 타깃 기준이며 실제 테스트를 실행했다는 뜻은 아니다.

타깃이나 의존성 변경 시 이 표와 [구조도 JSON](diagrams/mulimi-project-architecture.json)을 함께 갱신한다. 구조도 JSON의 `meta.repository.revision`은 실제 검토한 커밋으로 맞추고, [ARCHITECTURE](../ARCHITECTURE.md)의 규율을 따른다.

재생성 명령은 [하네스 산출물 절차](harness-engineering.md#architecture-artifacts)를 따른다. 앱 구조도에는 `mulimi_diagram="mulimi-project-architecture"`를 사용한다. [하네스 운영 구조도](harness-engineering.md#operating-map)는 문서·검증·전달 흐름을 설명하는 별도 산출물이다.

HTML은 직접 편집하지 않는다. 검증 기준은 showcase 9/9, 오류·경고 0이며, 화면 검증 후 라이트·다크 캡처도 직접 확인한다. 자동 화면 검증 receipt의 `visualReview: pending`은 육안 검증 결과를 대신하지 않는다.


## 생성 검증 결과

구조도의 소스 참조 33개를 이관 커밋에서 확인했다. 생성·화면 검증의 HTML 해시가 일치한다.

```text
source_revision: 17f42c932e44cc5d37d568f20b36728d12d20c53
diagram_type: architecture
output: Docs/diagrams/mulimi-project-architecture.html
specification_sha256: aad4253fc8a4bf80ddb6b7f8d22e41c2ee2a5c7abc5d36c71555f5aadb12a043
specification_bytes: 12903
artifact_sha256: 63eab421009e811bd52c14b44f89c353b629b63c4d910ee4cf03f1c8f7bfa423
artifact_bytes: 724109
validation: 9/9 showcase, 0 errors, 0 warnings
visual_review: passed
```

1440×900, 1600×1000, 1920×1080, 2048×1320에서 가로·세로 넘침과 범례·탐색 도구 겹침이 없었다. [라이트·다크 캡처 4장](diagrams/mulimi-project-architecture.visual-check.html)에서 노드 이름, 연결선, 역할별 타깃 설명을 직접 확인했다. READ·정지 화면 기준이다.

저장소 검증(2026-10-10, #356): Xcode **27.0 (27A266a)**, Tuist **4.205.0**. `make lint` 328개 파일 위반 0, `make arch-check`, 경계 fixture 7개, `tuist generate --no-open` 통과. iPhone 17e/iOS 26.5에서 MulimiUISystem 5개(9건), Hydration Domain/Data/Presentation 67/7/104개, Challenge Domain/Data/Presentation 10/3/6개 통과. Mulimi 서명 없는 iOS Debug 빌드도 성공했다. UI 비교와 접근성 확인 결과는 [#356 실행 기록](exec-plans/completed/2026-10-10-issue-356-design-system.md)에 남긴다.

이전 저장소 검증(2026-09-29, #336): Xcode **27.0 (27A266a)**, Tuist **4.205.0**에서 `make lint`(316개 파일, 위반 0), `make arch-check`, `tuist generate --no-open`을 통과했다. Watch SE 3 40mm/watchOS 27의 `WatchHydrationTests`는 정의 6개·매개변수 포함 12건, iPhone 17e/iOS 27의 `HydrationDomain` 65개·`HydrationData` 6개·`HydrationPresentation` 91개가 통과했다. Watch Debug Simulator 및 워치를 포함한 iOS Release 서명 없는 빌드도 통과했다. 실기기 HealthKit 동기화·권한 검증은 별도다.

이전 저장소 검증(2026-09-26): Xcode **27.0 (27A266a)**, Tuist **4.205.0**에서 다음을 직접 확인했다.

- `make lint`: 315개 파일에서 위반 0개. `make arch-check`, `tuist generate --no-open`, `git diff --check` 통과.
- `xcodebuild build -workspace Mulimi.xcworkspace -scheme MulimiWatch -destination 'generic/platform=watchOS Simulator' CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO`: Debug/watchOS Simulator 27 SDK 빌드 통과. 첫 실행은 샌드박스의 CoreSimulator 접근 차단으로 실패했으며, 시스템 접근을 허용한 재실행에서 통과했다.
- `xcodebuild build -workspace Mulimi.xcworkspace -scheme Mulimi -configuration Release -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO`: 워치 포함 iOS Release 빌드 통과. 시뮬레이터 워치 앱과 iOS 앱에 포함된 워치 앱 모두 실행 파일·DI 프레임워크·현지화·HealthKit 설명·`WKApplication`을 확인했고, WatchKit 확장 번들은 없다.
- `xcodebuild test -workspace Mulimi.xcworkspace -scheme HydrationPresentation -destination 'platform=iOS Simulator,id=AE461422-2BC0-40BF-BD1A-6AE54AEFECB8' -sdk iphonesimulator -only-testing:HydrationPresentationTests/HydrationReminderActionHandlerTests -parallel-testing-enabled NO`: iPhone 18 Pro/iOS 27.0에서 테스트 정의 4개, 매개변수 실행 포함 6건 통과.
- `graphify update .`: 격리된 `GRAPHIFY_OUT`에서 AST-only 갱신. 공유 그래프에 생성물 출처 노드와 세션 학습 섹션이 없는 것을 확인했다. 문서 의미 재분석은 수행하지 않았다.

[#321 실행 당시](exec-plans/active/2026-09-18-issue-321-notification-quick-log.md) 전체 빌드를 막던 WatchKit 확장 형식은 [Apple의 단일 타깃 전환 지침](https://developer.apple.com/documentation/watchos-apps/migrating-to-a-single-target-watchos-app)에 맞춰 제거했다. 이후 드러난 `AppDelegate`의 Swift 6 전송 오류도 알림 객체 대신 `String`·`Date`·`Bool` 값만 MainActor에 전달하도록 수정했다. 실기기 서명·설치와 HealthKit 권한 동작은 이번 서명 없는 빌드 검증에 포함하지 않았다.

AppDelegate는 #321에서 추가한 알림 카테고리·전달 영수증·실패 안내를 `HydrationReminderImplement`에서 호출한다. 영수증은 `UserDefaults.standard`에 요청별 마지막 성공 전달 시각만 보관하고, 실제 수분 기록과 중복 방지 sync metadata는 HealthKit에 둔다.

#350에서는 WatchHydrationTests를 추가해 실제 Data 오류 전파, 저장 전 조회 실패, 저장·초기화 후 조회 실패와 날짜 경계를 검증한다. 수분 조회는 오류를 던지는 계약이며 마지막 정상 값은 화면 메모리에만 남는다. 위젯은 실패 상태로 앱의 기존 기록 딥링크를 연다.
