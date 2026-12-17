# #399 · 수분 기록 분석의 수집 범위와 검증

**2026-12-17 결정** · [#397](https://github.com/gaeng2y/Mulimi/issues/397)의 질문은 온보딩 후 첫 저장에서 막히는지, 이후 다른 날에도 기록하는지다. [#398](https://github.com/gaeng2y/Mulimi/issues/398)의 분모와 기간을 검토 기준으로 삼았다. [#394](https://github.com/gaeng2y/Mulimi/issues/394)에서 수집 허용 범위와 기존 자료 처리를 확인하기 전까지 **외부 전송을 중단한다.** 기존 2.8.0에서 기록량과 목표량 속성이 포함된 이벤트의 서버 수신을 [집계로 확인했다](#기존-280-수신-대조). 이 브랜치의 배포 후 차단 효과와 기존 자료 삭제는 미검증이다.

[이전 태그](https://github.com/gaeng2y/Mulimi/tree/2.8.0) · [변경 커밋](https://github.com/gaeng2y/Mulimi/commit/dde9cbd3620445ef6690fc79f43c0a10e2bfafcb) · [현재 이벤트 계약](../../product-specs/analytics-events.md) · [운영 기준](../../product-specs/analytics-operations.md)

## 35개 항목별 결정

검토 대상은 [2.8.0 계약](https://github.com/gaeng2y/Mulimi/blob/2.8.0/Docs/product-specs/analytics-events.md) 35개다. 아래 속성은 앱 안의 테스트에서 확인할 최소값이다. ‘유지’와 ‘축소’는 로컬 호출을 뜻한다. 이 브랜치의 NoOp 저장소는 이를 보관하거나 전송하지 않는다. ‘중단’ 1건을 제외한 34개를 현재 계약에 둔다. 소비처는 결과를 사용할 의사결정이며, 실제 대시보드 가동 여부는 확인되지 않았다. 재검토일은 제안 일정으로, 자동으로 수집을 켜지 않는다.

### 상시 확인 3개 · 2026-12-24 재검토

| 이벤트 | 발생 시점 | 질문 | 필요한 속성 | 소비처 | 결정과 근거 |
| --- | --- | --- | --- | --- | --- |
| `onboarding_completed` | 최초 완료 처리 | 첫 저장의 분모가 몇 건인가? | source | #398 진입 주 | 유지. 중복 호출과 복원 제외 |
| `water_logged` | 쓰기 성공 | 첫 저장과 반복은 몇 건인가? | source, serving_type | #398 첫 저장·반복 | 축소. 실제 양과 목표를 제거하고 경로만 구분 |
| `water_log_failed` | 시도 차단 또는 실패 | 어느 단계가 막혔는가? | source, serving_type, failure_reason | #400 홈 쓰기 안정성 | 축소. 수량과 원문 오류를 제외하고 사전 조회와 쓰기를 분리 |

### 권한·알림 안내 진단 11개 · 2026-12-24 재검토

| 이벤트 | 발생 시점 | 질문 | 필요한 속성 | 소비처 | 결정과 근거 |
| --- | --- | --- | --- | --- | --- |
| `hydration_reminder_priming_viewed` | 알림 안내 노출 | 안내까지 도달했나? | status | 알림 안내 QA | 유지. 노출 중복 검사 |
| `hydration_reminder_request_tapped` | 알림 허용 탭 | 사용자가 요청했나? | status | 알림 요청 QA | 유지. 자동 요청 감지 |
| `hydration_reminder_permission_authorized` | 요청 후 허용 | 요청이 승인됐나? | source, status | 알림 요청 QA | 유지. 기허용과 분리 |
| `hydration_reminder_permission_denied` | 요청 후 거절 | 거절 후에도 진행되나? | source, status | 알림 요청 QA | 유지. 건너뛰기와 분리 |
| `hydration_reminder_priming_skipped` | 나중에 선택 | 직접 연기했나? | status | 알림 안내 QA | 유지. 이탈 오판 방지 |
| `healthkit_permission_gate_viewed` | 미허용 상태 안내 노출 | 게이트를 실제로 봤나? | status | 권한 안내 QA | 유지. 기허용 제외 |
| `healthkit_permission_request_tapped` | 쓰기 권한 요청 탭 | 권한을 직접 요청했나? | status | 권한 요청 QA | 유지. 필수 퍼널 단계에서 제외 |
| `healthkit_permission_authorized` | 쓰기 허용 확인 | 기허용과 복귀도 잡히나? | source, status | #398 기존 퍼널 비교 | 유지. 요청 탭 없이 발생 가능 |
| `healthkit_permission_denied` | 쓰기 거절 확인 | 설정 복구가 필요한가? | source, status | 권한 복귀 QA | 유지. 상태별 중복 검사 |
| `healthkit_permission_settings_tapped` | 설정 열기 탭 | 복구를 시도했나? | status | 권한 복귀 QA | 유지. 성공과 분리 |
| `healthkit_permission_refresh_tapped` | 직접 다시 확인 | 수동 재확인이 필요했나? | status | 권한 복귀 QA | 유지. 자동 복귀와 분리 |

### 기능별 검토 18개 · 2027-01-14 재검토

| 이벤트 | 발생 시점 | 질문 | 필요한 속성 | 소비처 | 결정과 근거 |
| --- | --- | --- | --- | --- | --- |
| `hydration_reminder_action_selected` | 중복 제외 알림 액션 진입 | 선택이 처리됐나? | source, within_attribution_window | #321 액션 QA | 유지. 전달 시각 대신 구간만 사용 |
| `hydration_reminder_action_result` | 액션 처리 종료 | 선택이 어디서 막혔나? | source, status, within_attribution_window | #321 결과 QA | 유지. 성공 건수 합산 제외 |
| `hydration_reminder_opened` | 알림 본문 탭 | 본문과 액션이 구분되나? | 없음 | #321 진입 QA | 유지. 열람률 분모 없음 |
| `hydration_comeback_eligible` | 공백 후 기록 탭 도달 | 대상이 한 번만 잡히나? | source, context | #323 대상 QA | 유지. 공백 일수 제외 |
| `hydration_comeback_viewed` | 컴백 카드 표시 | 대상이 카드를 봤나? | source, context | #323 노출 QA | 유지. 자격과 노출 분리 |
| `hydration_comeback_cta_tapped` | 카드에서 한 잔 탭 | 저장 시도가 있었나? | source, context | #323 행동 QA | 유지. 저장과 분리 |
| `hydration_comeback_dismissed` | 직접 닫기 | 직접 거절했나? | source, context | #323 닫기 QA | 유지. 탭 이탈 제외 |
| `app_review_request_attempted` | 리뷰 API 호출 직전 | 요청 조건이 중복됐나? | source, context | 리뷰 요청 QA | 유지. 표시 여부 추정 금지 |
| `routine_created` | 루틴 생성 성공 | 생성이 완료됐나? | source, enabled, weekday_count | 루틴 생성 QA | 유지. 제목·요일·시각 제외 |
| `routine_updated` | 수정 성공 | 수정과 생성이 구분되나? | source, enabled, weekday_count | 루틴 편집 QA | 유지. 실패 제외 |
| `routine_deleted` | 삭제 성공 | 삭제가 실제 반영됐나? | source, enabled, weekday_count | 루틴 삭제 QA | 유지. 실패 제외 |
| `insight_cta_tapped` | 인사이트 행동 처리 | 어떤 안내를 이용했나? | source, context, action | 인사이트 QA | 유지. 기록 성공과 별도 |
| `challenge_cta_tapped` | 챌린지 행동 탭 | 어느 행동을 선택했나? | source, challenge_kind, action | 챌린지 QA | 유지. 점수·기록 제외 |
| `starter_plan_viewed` | 스타터 안내 노출 | 시작 안내가 보였나? | source | #320 진입 QA | 유지. 화면 내 중복 검사 |
| `starter_plan_action_tapped` | 다음 단계 선택 | 어느 단계로 이동했나? | source, action | #320 이동 QA | 유지. 완료와 구분 |
| `starter_plan_method_selected` | 빠른 기록 방법 변경 | 어떤 방법을 골랐나? | source, action | #320 안내 QA | 유지. 설치로 간주하지 않음 |
| `starter_plan_completed` | 준비 상태 재확인 후 완료 | 단계가 충족됐나? | source | #320 완료 QA | 유지. 반복 사용 지표 제외 |
| `starter_plan_dismissed` | 다시 보지 않기 저장 | 직접 닫았나? | source | #320 닫기 QA | 유지. 뒤로 가기 제외 |

### 중복·축소 검토 3개 · 2026-12-24 재검토

| 이벤트 | 발생 시점 | 질문 | 필요한 속성 | 소비처 | 결정과 근거 |
| --- | --- | --- | --- | --- | --- |
| `water_preset_logged` | 프리셋 저장 직후 | 프리셋이 사용됐나? | 없음 | 빠른 기록 QA | 중단. `water_logged.serving_type = preset`으로 확인 가능 |
| `daily_goal_changed` | 다른 목표로 변경 | 어디서 목표를 바꿨나? | source | 설정 QA | 축소. 이전·새 목표 모두 제거 |
| `hydration_comeback_record_result` | 컴백 시도 반환 | 카드 시도가 실패했나? | source, context, status | #323 시도 QA | 유지. 실패도 포함하는 진단용 결과로만 사용 |

## 전송 경계와 기존 자료

| 위험 | 2.8.0(39) 태그에서 확인한 코드 | 변경과 재검증 | 운영에서 확인할 일 |
| --- | --- | --- | --- |
| 사용자 연결 | 로그인 성공·세션 복원에서 Apple 식별자로 identify. 재로그인 시 같은 계정 연결 가능 | 식별 API와 호출 삭제. 로그인·복원·재로그인에서 추가 이벤트 0건 | 기존 별칭·프로필·내보내기 연결 범위를 확인한다. 로그아웃 시 reset을 기존 원격 자료 삭제로 보지 않는다. |
| 기록량과 목표 | 성공·프리셋·실패·목표 변경에 정확한 값 포함 가능 | `volume_ml`, `daily_goal_ml`, `previous_goal_ml`, `new_goal_ml` 제거. 성공·실패·목표 변경 테스트와 앱 검사 | 기존 수신을 확인했다. 수집 근거가 없는 자료의 접근과 보관을 제한하고 삭제 범위를 정한다. |
| SDK 자동 속성 | [3.69.0 Context](https://github.com/PostHog/posthog-ios/blob/1c9b3178746c8102c854c2569047aedcfdec8a0c/PostHog/PostHogContext.swift)에서 앱 버전·빌드, 기기 모델, OS 등 생성. 생명주기 수집 켬. 화면·요소·푸시 자동 추적 끔 | SDK 의존성·토큰 주입·초기화 제거. 앱과 위젯은 NoOp, Watch는 별도 조립 | 자동 이벤트와 식별·세션 속성, 이전 버전의 계속된 유입과 SDK 대기열까지 별도 확인한다. |
| 오류 본문 | [기존 어댑터](https://github.com/gaeng2y/Mulimi/blob/2.8.0/Project/Core/Analytics/Data/Sources/PostHogAnalyticsRepository.swift)에서 오류 자동 수집을 켬. [예외 처리기](https://github.com/PostHog/posthog-ios/blob/1c9b3178746c8102c854c2569047aedcfdec8a0c/PostHog/ErrorTracking/PostHogExceptionProcessor.swift)가 예외 내용과 호출 스택을 조립할 수 있음 | 자동 오류 수집·별도 dSYM 업로드 제거. 앱의 실패 분류에는 고정 코드만 사용 | 오류 인덱스와 심볼 보관도 별도 확인한다. 본문·스택·개인별 시각은 공개하지 않는다. |

동일 설치 내 첫 저장과 다른 날의 반복 확인에는 계정 간 연결이 필요하지 않다. 현재는 설치 ID도 만들지 않는다. 향후 허용될 경우에만 설치 내 임의 ID를 후보로 검토한다. 로그아웃·동의 철회 시 새 구간으로 분리하고 복원·재설치·다른 기기의 동일인을 추정하지 않는다. 식별자를 바꿔도 건강 관련 사용 정보를 외부로 보낼 근거가 생기지 않는다.

[Apple 심사 지침 5.1](https://developer.apple.com/app-store/review/guidelines/#privacy)과 [App Privacy 안내](https://developer.apple.com/app-store/app-privacy-details/)를 기준으로 #394에서 제3자 처리 목적과 고지·동의, 접근자, 실제 보관 기간, 철회·삭제 절차와 배포 표시를 대조한다. HealthKit 쓰기 권한은 분석 동의로 사용하지 않는다. 제품 분석과 마케팅 자료를 사용자 단위로 결합하지 않는다.

**운영 후속** · 2026-12-24에 운영자가 접근 권한과 수집 근거를 재점검한다. 기존 프로젝트의 추가 유입 통제, 조회·내보내기 제한, 보관 만료일과 백업·복제본의 삭제 범위를 기록한다. 삭제는 권한과 보존 의무를 확인한 뒤 수행하고, 같은 조건의 집계로 잔여 건수와 재유입을 확인한다. 이 변경은 배포 중인 앱과 서버 설정에 적용되지 않았다. 기존 자료는 속성 유무와 건수만 집계했다. 원문을 열람하거나 서버 설정·저장 자료를 변경하지 않았다.


## 경로별 검증

검증일은 2026-12-17이다. Xcode 27.2(27B52), Tuist 4.206.0, iPhone 17(iOS 27.2), Apple Watch Series 12(watchOS 27.0)에서 합성 입력과 메모리 대역을 사용했다. **아래 실제 건수는 분석 대역이 받은 호출 수**다. 기존 버전의 서버 집계는 아래에 별도로 기록한다. 합성 입력과 일대일로 연결할 수 있는 외부 검증 표본은 확인되지 않았다. 실제 건강 기록, 이벤트 원문, 사용자 식별자, 건강 화면을 사용하지 않았다.

| 경로·조건 | 기대 → 관찰 | 근거·해석 |
| --- | --- | --- |
| 로그인·복원·로그아웃 후 재로그인 | 제품 이벤트 0 → 0, 로그아웃 reset 1 → 1 | AuthenticationViewModelTests. 식별 API 제거. 원격 프로필 병합 여부는 미검증 |
| 온보딩 완료 두 번과 복원 후 완료 재호출 | 완료 1 → 수정 전 3, 수정 후 1 | OnboardingViewModelTests.singleCompletion. 설정 쓰기도 3 → 1 |
| HealthKit 기허용 후 재진입 | 허용 1 → 1, 요청 탭 0 → 0 | HealthKitPermissionViewModelTests.previouslyAuthorized |
| 거절 후 설정에서 복귀 | 수동 탭 없이 허용 1 → 1 | appActivationTracksRecoveredAuthorization. 실기기 시스템 권한 창은 미검증 |
| 알림 기허용 | 프라이밍 이벤트 0 → 0 | HydrationReminderPermissionViewModelTests. 요청·거절·건너뛰기도 별도 확인 |
| 홈 한 잔·직접 입력·프리셋 | 성공 각 1 → 각 1, 별도 프리셋 0 → 0 | DrinkWaterViewModelTests. 직접 입력과 프리셋은 메인 UI에 없어 메서드만 검증했다. 같은 양을 직접 입력해도 custom으로 분류 |
| 홈 사전 조회·권한·목표 초과·쓰기 실패 | 각 실패 1 → 각 1, 성공 0 → 0 | 순서대로 `preflight_read_failed`, `healthkit_permission_required`, `daily_goal_exceeded`, `healthkit_write_failed`. 저장 직전 차단만 포함하며 비활성 버튼이나 입력 검증은 시도로 세지 않는다. |
| 인사이트 복구 | 성공 시 저장 1 → 1, 실패 시 저장 0 → 0 | HydrationInsightViewModelTests. CTA 제외 |
| 같은 알림 중복 탭과 다음 알림 | 서로 다른 전달 2건에 선택 2 → 2, 결과 2 → 2, 저장 2 → 2 | HydrationReminderActionHandlerTests. 실패 시 저장 0 → 0. 전달·노출 분모가 없으므로 열람률 계산 제외 |
| 컴백 | 성공 시 저장 1 → 1, 실패 시 0 → 0 | DrinkWaterViewModelTests. 부가 결과를 합산하지 않는다. |
| App Intent·위젯 | 공통 경로의 기존 수신 확인, 개별 진입점 미검증 | [공유 소스](../../../Project/App/Sources/AppIntents/LogWaterAppIntent.swift)는 `app_intent`를 공통으로 사용한다. 단축어·Siri·위젯·Control을 구분할 수 없다. [앱과 위젯 조립](../../../Project/App/DependencyInjection/Implement/Production/DataAssembly.swift)은 NoOp이다. |
| Watch | 별도 모듈 테스트 통과, 기기 간 수신 미검증 | WatchDependencyInjectionImplement와 WatchHydrationImplement가 독립적으로 기록한다. iPhone 이벤트 부재를 미사용으로 계산하지 않는다. |

### 빌드와 검사

- `tuist install`, `tuist generate --no-open`, `make lint`, `make arch-check`, `git diff --check`를 통과했다. 설정 파일과 빌드 스크립트는 `plutil -lint`와 `sh -n`으로 확인했다.
- `xcodebuild test -workspace Mulimi.xcworkspace -scheme <스킴> -destination 'platform=iOS Simulator,id=<기기>'`로 AccountImplement 45개, HydrationImplement 182개, HydrationReminderImplement 28개가 통과했다. watchOS Simulator에서 WatchHydrationImplement 24개도 통과했다. 총 279개다.
- 초기 계정 테스트에서 완료 중복을 재현한 뒤 같은 테스트를 다시 실행했다. 잘못 지정한 HealthKitImplement 스킴은 존재하지 않는다. 권한 테스트는 HydrationImplement에 있다. 알림 테스트는 빌드 DB 잠금이 풀린 뒤 순차 실행해 통과했다.
- 새 DerivedData에서 서명 없는 Release 빌드 성공. 기존 SSU 아카이브 오류 문구와 일부 App Intents 메타데이터 생략, AccentColor 및 Foundation Models 경고가 남는다. Siri 발화 및 단축어 실행, 서명·배포는 미검증이다.

```sh
out="$(mktemp -d)"
xcodebuild build -workspace Mulimi.xcworkspace -scheme Mulimi -configuration Release \
  -destination 'generic/platform=iOS' -derivedDataPath "$out" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO
python3 Docs/validation/issue-399/check-release.py "$out/Build/Products/Release-iphoneos/Mulimi.app"
```

위 검사로 앱·위젯·Watch의 2.8.0(39)과 파일 115개에서 차단 대상 설정·문자열 0개를 확인했다. 정적 검사와 대역 테스트만으로 서버 미수신을 확정할 수 없다.

### 기존 2.8.0 수신 대조

**2026-12-17 확인.** 12월 5일부터 16일까지 한국 시간 기준 12일을 집계했다. 2.8.0 태그 날짜부터 확인 전날까지를 택했다. PostHog에서 앱 네임스페이스와 버전이 일치하는 행만 골랐다. 성공과 실패는 이벤트 행 수이며, 반복 행동이나 사용자 수로 해석하지 않는다.

| 빌드 | 에뮬레이터 / TestFlight / 사이드로드 | 전체 행 | 제품 이벤트 행 | 35종 중 관측 | 저장 성공 행 | 고유 저장 이벤트 키 |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| 45 | 거짓 / 거짓 / 거짓 | 424 | 225 | 27 | 108 | 104 |
| 39 | 거짓 / 참 / 참 | 79 | 28 | 4 | 13 | 13 |
| 39 | 참 / 거짓 / 거짓 | 49 | 20 | 3 | 14 | 14 |

[태그의 버전 설정](https://github.com/gaeng2y/Mulimi/blob/2.8.0/Tuist/ProjectDescriptionHelpers/AppVersion.swift)은 39다. GitHub에서 해당 태그 커밋의 Xcode Cloud 아카이브 성공을 확인했다. 배포 필터를 통과한 빌드는 45이며 App Store Connect의 출시 빌드 번호와 대조하기 전까지 **배포 후보**로 표시한다. 빌드 39의 두 환경은 내부 실행으로 분리했다. 이 기간에 별도 합성 실행을 구분하는 표식이나 사전 기대 건수는 확보하지 못했다. 이 표에서 #399의 로컬 실행 건수를 빼거나 더하지 않는다.

빌드 39에서는 TestFlight 저장 성공 13행과 시뮬레이터 저장 성공 14행 모두에 기록량·목표량 속성이 있었다. 두 환경에서 각각 전체 행 수와 고유 이벤트 키 수가 같았다. 서로 다른 키로 같은 동작이 두 번 전송됐는지는 집계만으로 알 수 없다.

**배포 후보의 위험과 조치**

- 저장 성공 108행 모두에 `volume_ml`과 `daily_goal_ml`이 함께 있었다. 목표 변경 9행 모두에 `previous_goal_ml`과 `new_goal_ml`이 있었다. 실패 이벤트에서도 기록량과 목표량 속성이 관측됐다. 값은 조회하지 않았다. 이 브랜치는 네 속성을 제거했다.
- 저장 성공 108행 모두에 `$is_identified`가 참으로 표시됐고 103행에 GeoIP 도시 속성이 있었다. 식별 플래그만으로 Apple 식별자와의 일치 여부를 확정할 수 없다. 도시 속성의 존재만 확인했으며 기기 위치 권한이나 GPS 사용을 추정하지 않는다. 기존 수신 경로와 서버 측 속성 보강을 #394의 검토 범위에 포함한다.
- 전체 424행의 고유 이벤트 키는 417개다. 저장 성공 중 100개 키는 한 번, 4개 키는 두 번씩 나타났다. 중복된 각 쌍의 경로와 입력 유형은 일치했다. 홈은 68행에 고유 키 64개, App Intent는 40행에 40개였다. 이벤트 키 중복은 HealthKit 중복 저장의 증거가 아니다. 수신 중복 원인을 확인하기 전에는 행 수를 저장 횟수로 쓰지 않는다.
- 생명주기 172행과 `$rageclick` 22행, `$identify` 5행을 제품 이벤트 225행과 분리했다. 전체 행과 고유 키의 차이 7건 중 저장 성공 외 3건은 생명주기 2건과 `$rageclick` 1건이다. 같은 필터에서 `$exception`은 관측되지 않았다. 앱 속성이 없는 오류나 별도 오류 저장소의 상태는 미검증이다.
- 35개 중 관측하지 못한 8종은 `hydration_reminder_permission_denied`, `hydration_reminder_priming_skipped`, `hydration_reminder_action_selected`, `hydration_reminder_action_result`, `water_preset_logged`, `hydration_comeback_dismissed`, `routine_deleted`, `starter_plan_dismissed`다. 액션·인사이트·프리셋별 저장 수신을 따로 입증할 수 없으며, 표본 부재와 계측 누락은 구분할 수 없다.

**보관과 접근** · 이벤트 보관 기본값은 12개월이다. 개별 자료의 실제 삭제 일정은 확인되지 않았다. 조회 당시 활성 일괄 내보내기와 외부 전송 대상은 각각 0개였다. 과거 반출, 수동 내보내기, 접근자별 권한과 복제본 상태는 별도 확인이 필요하다.

**재검증 방법** · 같은 조건에서 원문이나 개별 식별자를 반환하지 않는 집계만 실행한다. 아래 쿼리는 배포 후보의 전체 건수와 주요 위험을 대조한다. 보관 만료나 지연 수신에 따라 이후 결과는 달라질 수 있다.

```sql
SELECT
    count() AS total_rows,
    uniqExact(uuid) AS unique_event_keys,
    countIf(event = 'water_logged') AS save_rows,
    uniqExactIf(uuid, event = 'water_logged') AS unique_save_keys,
    countIf(event = 'water_logged' AND properties.volume_ml IS NOT NULL
            AND properties.daily_goal_ml IS NOT NULL) AS with_both_amounts,
    countIf(event = 'water_logged' AND properties.$is_identified = true) AS identified_saves,
    countIf(event = 'water_logged' AND properties.$geoip_city_name IS NOT NULL) AS with_city
FROM events
WHERE timestamp >= toDateTime('2026-12-04 15:00:00', 'UTC')
  AND timestamp < toDateTime('2026-12-16 15:00:00', 'UTC')
  AND properties.$app_namespace = 'gaeng2y.DrinkWater'
  AND properties.$app_version = '2.8.0'
  AND properties.$app_build = 45
  AND properties.$is_emulator = false
  AND properties.$is_testflight = false
  AND properties.$is_sideloaded = false
```

### 수신 검증과 새 기준선

| 대상 | 필터와 기대 | 실제 수신 | 판정 |
| --- | --- | --- | --- |
| 기존 2.8.0 | 사전 합성 시나리오 미확보 | 배포 후보 424행, 내부 환경 128행 | 수신 확인. 기존 이벤트의 실제 기대 대비 누락률과 저장 동작의 중복 여부는 미검증이다. |
| #399 로컬 Release 2.8.0(39) | 위 커밋에서 만든 서명 없는 산출물. 제품 이벤트·생명주기·오류·식별의 외부 전송 기대 0 | 확인 불가 | 기존 내부 실행과 버전·빌드 설정이 같다. 로컬 산출물은 운영 통계에서 제외한다. |
| 다음 배포 | 별도 빌드 번호와 내부 검증 환경을 먼저 확인한다. 중단 상태에서는 각 경로의 외부 전송 기대 0 | 미배포 | 합성 시나리오별 네트워크와 서버 집계 대조가 필요하다. |

동일한 격리 환경에서 사전 유입을 확인한 뒤 한 경로씩 실행한다. 테스트 전용 프로젝트 또는 검증용 집계가 분리되는 때에만 수신 지연을 기다려 전후 차이를 비교한다. 로컬 기대와 수신 기대를 분리하고, 수신 기대보다 작은 차이는 누락, 큰 차이는 중복 또는 예기치 않은 유입으로 조사한다. 표본을 분리할 수 없으면 미검증으로 둔다. 실사용자의 기록을 가져오거나 추정치로 채우지 않는다.

#400의 수치 비교는 중단한다. 기존 계정 기준선은 이어 붙이지 않는다. 새 기준선은 #394 확인, 승인된 새 버전 배포, 식별·수신 대조를 모두 통과한 뒤 **첫 월요일 00시 KST**부터다. 시작일은 조건 충족 시 해당 날짜로 기록한다. 검증 전에는 첫 저장률·반복률과 마케팅 시작 여부를 판정하지 않는다.
