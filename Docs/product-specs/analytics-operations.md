# Analytics Operations

## Goal

PostHog에 쌓이는 이벤트를 제품 의사결정에 쓸 수 있는 퍼널, 인사이트, 대시보드, QA 기준으로 운영한다. 이벤트 이름과 파라미터 계약은 [Analytics Events](analytics-events.md)를 기준으로 하고, 이 문서는 그 이벤트를 어떻게 볼지 정의한다.

## Non-Goals

- 새 analytics SDK 추가
- 이벤트 이름 대규모 변경
- 외부 BI 도구 도입
- 개인정보, 건강 원본 값, 자유 입력 텍스트 수집

## #399 전송 중단과 비교 기준

2026-12-17 이후 이 브랜치의 모든 구성은 외부 전송을 중단한다. 아래 대시보드와 퍼널은 과거 설계다. [35개 검토표·합성 검증과 재개 조건](../validation/issue-399/README.md)을 먼저 확인한다. 수신 자료가 없을 때 0으로 집계하지 않는다.

- #398 검토안은 첫 `onboarding_completed` 이후 24시간 이내(경계 포함) `water_logged`를 첫 저장으로 본다. 첫 저장일 D0부터 D6까지 KST로 서로 다른 3일 이상 저장했는지 비교한다. 기존 권한 포함 퍼널은 같은 집단에서 참고하고 기허용자의 요청 탭을 요구하지 않는다.
- 홈 쓰기 실패율은 양쪽 모두 `source = drink_water_main`에서 쓰기 실패 / (쓰기 실패 + 저장 성공)으로 계산한다. `failure_reason = healthkit_write_failed`만 쓰기 실패다. 사전 조회·권한·목표 초과·입력 오류와 알림·컴백 부가 결과는 제외한다. 분모가 0이면 계산하지 않는다.
- 수집 방식이 바뀐 기간은 이어 붙이지 않는다. 새 기준선이 확정될 때까지 #400 판단을 보류한다.

## Core Funnel

첫 진입부터 반복 기록과 루틴 생성까지의 핵심 퍼널은 아래 순서로 본다.

```text
onboarding_completed
-> healthkit_permission_gate_viewed
-> healthkit_permission_request_tapped
-> healthkit_permission_authorized
-> water_logged
-> repeat water_logged
-> routine_created
```

### Funnel Step Definitions

| Step | Event | Measurement Meaning |
| --- | --- | --- |
| Onboarding complete | `onboarding_completed` | 사용자가 온보딩 마지막 CTA를 눌러 권한 게이트로 이동 |
| Permission gate viewed | `healthkit_permission_gate_viewed` | HealthKit 권한 설명 화면 노출 |
| Permission request tapped | `healthkit_permission_request_tapped` | 권한 요청 CTA 탭 |
| Permission authorized | `healthkit_permission_authorized` | HealthKit 권한 허용 확인 |
| First water logged | `water_logged` | 권한 허용 이후 첫 수분 기록 성공 |
| Repeat water logged | 두 번째 `water_logged` | 같은 PostHog person/distinct ID 기준 반복 기록 |
| Routine created | `routine_created` | 루틴 생성 저장 성공 |

`repeat water_logged`는 별도 이벤트가 아니다. Funnel에서 `water_logged`를 두 번째 step으로 추가해 서로 다른 두 번의 기록으로 계산하고, 장기 빈도는 Trends 또는 cohort 조건으로 산출한다.

## Dashboard Sections

마케팅 실험의 North Star와 판정 규칙은 [Growth Scorecard](growth-scorecard.md)를 단일 기준으로 사용한다.

### Activation

| Metric | Source | Use |
| --- | --- | --- |
| Onboarding completion count | `onboarding_completed` | 온보딩 통과 규모 확인 |
| HealthKit request rate | `healthkit_permission_request_tapped / healthkit_permission_gate_viewed` | 권한 CTA 설득력 확인 |
| HealthKit authorization rate | `healthkit_permission_authorized / healthkit_permission_request_tapped` | 시스템 권한 허용률 확인 |
| First water log conversion | first `water_logged / healthkit_permission_authorized` | 권한 허용 후 핵심 행동 전환 확인 |

### Engagement

| Metric | Source | Use |
| --- | --- | --- |
| Water log count by source | `water_logged.source` | 앱, AppIntent/Siri/Shortcuts, 인사이트 같은 기록 진입점 비교 |
| Serving type mix | `water_logged.serving_type` | 기본 잔, 프리셋, 직접 입력 사용 패턴 확인 |
| Preset usage | `water_logged.serving_type = preset` | 별도 저장 건수를 더하지 않고 프리셋 비중 확인 |
| Shortcut failure rate | `water_log_failed.source == app_intent`, `failure_reason` | Shortcuts 실행 차단 사유와 실패율 확인 |
| Goal change count | `daily_goal_changed.source` | 설정 또는 추천 기반 목표 변경 비중 확인 |

### Routine And Coaching

| Metric | Source | Use |
| --- | --- | --- |
| Routine create/update/delete count | `routine_created`, `routine_updated`, `routine_deleted` | 루틴 관리 활성도 확인 |
| Insight CTA by action | `insight_cta_tapped.action` | 인사이트 카드가 기록/루틴/권한 행동으로 이어지는지 확인 |
| Challenge CTA by action | `challenge_cta_tapped.action` | 추천 챌린지의 루틴 전환 기여 확인 |

### Permission Recovery

| Metric | Source | Use |
| --- | --- | --- |
| Settings tap rate | `healthkit_permission_settings_tapped / healthkit_permission_denied` | 거부 후 설정 이동 의지 확인 |
| Refresh after settings | `healthkit_permission_refresh_tapped` | 설정 복귀 후 재확인 행동 확인 |
| Recovery authorization | `healthkit_permission_authorized.source == healthkit_permission_gate` | 설정 복구 흐름의 성공 여부 확인 |

## PostHog Insights Setup

### Funnel Insight

1. PostHog의 Product Analytics에서 New insight를 만들고 Funnel을 선택한다.
2. Step은 Core Funnel 순서로 추가한다.
3. 반복 기록은 `water_logged`를 두 번째 step으로 추가해 별도 발생을 요구한다.
4. Breakdown은 가능한 경우 `source`, `serving_type`, `status`를 우선 사용한다.
5. Date range는 출시 직후 7일, 안정화 후 28일 기준으로 본다.

### Saved Insights

아래 표는 dashboard 또는 saved insight로 먼저 만들어야 한다.

| View | Rows | Columns / Filters |
| --- | --- | --- |
| Permission Funnel | 이벤트 단계 | `status`, date range |
| Water Logging Mix | `source`, `serving_type` | event count, users |
| Preset Usage | `water_logged` 중 `serving_type = preset` | event count |
| Routine Lifecycle | event name | create/update/delete count |
| Coaching CTA | `context`, `action` | insight/challenge source filter |
| Goal Changes | `source` | previous/new goal distribution |

## PostHog Activity QA Checklist

재개가 허용된 경우 격리된 검증 환경에서 이벤트명과 허용 파라미터가 문서와 일치하고 한 사용자 행동당 의도한 횟수만 도착하는지 확인한다. 건강 원본 값이나 자유 입력 텍스트가 전송되면 실패로 본다. 현재는 로컬·Debug·Release 모두 외부 전송이 없어야 한다.

### Onboarding And Permission

- 온보딩 마지막 CTA 탭 시 `onboarding_completed`가 발생한다.
- HealthKit 권한 게이트 진입 시 `healthkit_permission_gate_viewed`가 1회 발생한다.
- 권한 요청 CTA 탭 시 `healthkit_permission_request_tapped`가 발생한다.
- 권한 허용 시 `healthkit_permission_authorized`가 발생하고 `status`는 `authorized`다.
- 권한 거부 또는 설정 필요 상태에서는 `healthkit_permission_denied`가 발생한다.
- 설정 이동 CTA 탭 시 `healthkit_permission_settings_tapped`가 발생한다.
- 설정 복귀 후 재확인 CTA 탭 시 `healthkit_permission_refresh_tapped`가 발생한다.

### Water Logging

- 기본 물 기록 성공 시 `water_logged`가 발생한다.
- 기본 기록의 `serving_type`은 `default_glass`다.
- 프리셋 기록 성공 시 `water_logged`만 1회 발생한다.
- 직접 입력 기록 성공 시 `water_logged.serving_type`은 `custom`이다.
- AppIntent/Siri/Shortcuts 기록 성공 시 `water_logged.source`는 `app_intent`다.
- AppIntent/Siri/Shortcuts 기록 차단 시 `water_log_failed.source`는 `app_intent`이고 `failure_reason`이 포함된다.
- 목표 초과로 기록이 차단된 경우 성공 이벤트를 보내지 않는다.

### Routine, Insight, Challenge

- 루틴 생성/수정/삭제 성공 시 각각 `routine_created`, `routine_updated`, `routine_deleted`가 발생한다.
- 인사이트 CTA 탭 시 `insight_cta_tapped`가 발생하고 `context`, `action`이 채워진다.
- 추천 챌린지 CTA 탭 시 `challenge_cta_tapped`가 발생하고 `challenge_kind`, `action`이 채워진다.
- 목표 수분량 변경 시 `daily_goal_changed`가 발생하고 이전/새 목표 값이 정수 ml로 들어간다.

### Starter Plan (#320)

- toolbar 버튼만 보인 상태에서는 `starter_plan_viewed`를 보내지 않는다. 체크리스트 진입 후 같은 ViewModel 생존 기간에 다시 들어와도 1회만 발생한다.
- 기록/루틴 이동은 `starter_plan_action_tapped`, 방법을 바꿔 선택하면 `starter_plan_method_selected`를 보낸다. 둘 다 실제 기록/루틴 저장/설치 성공으로 세지 않는다.
- 저장된 루틴 없이 편집기를 취소하거나 남은 수분 기록을 삭제하면 ‘준비 완료’가 막힌다. 실제 세 조건을 충족한 CTA만 `starter_plan_completed`를 보낸다.
- 다시 보지 않기는 `starter_plan_dismissed`를 1회 보낸다. 재실행·뒤로 가기·백그라운드는 새 완료/닫기 이벤트를 만들지 않는다.
- 파라미터는 `source = starter_plan`과 문서화한 `action`만 허용한다. 시작 시각·HealthKit 값·루틴 제목/UUID가 들어오면 실패다.
- 노출→방법 선택→준비 완료를 제품 이용 퍼널로 볼 수 있지만, 위젯/Watch 설치율이나 D7 개선 검증으로 보고하지 않는다. 현재는 테스트 대역에서 확인한다.

## Decision Rules

- HealthKit request rate가 낮으면 권한 게이트 카피와 CTA 우선순위를 점검한다.
- HealthKit authorization rate가 낮으면 시스템 권한 요청 전 설명과 신뢰 문구를 점검한다.
- First water log conversion이 낮으면 권한 허용 직후 기록 CTA 노출 여부를 점검한다.
- Repeat water logged 비중이 낮으면 위젯, Watch, Siri/Shortcuts 같은 빠른 기록 진입점을 우선 검토한다.
- `serving_type == default_glass`에 과도하게 몰리면 기본 기록량 설정 또는 Shortcuts 수분량 파라미터 확장을 검토한다.
- `insight_cta_tapped`는 높지만 `routine_created`가 낮으면 CTA 이후 루틴 생성 흐름의 마찰을 점검한다.
- 온보딩/권한 전환 실험은 [Onboarding and HealthKit Conversion Experiments](onboarding-healthkit-conversion-experiments.md)의 baseline window, success threshold, stop rule을 따른다.

## Follow-Up Handling

운영 중 이벤트나 파라미터가 부족하면 바로 이름을 바꾸지 않는다.

1. 누락된 의사결정 질문을 적는다.
2. 기존 이벤트와 파라미터로 답할 수 있는지 확인한다.
3. 답할 수 없을 때만 `Docs/product-specs/analytics-events.md`를 먼저 갱신한다.
4. 코드 변경 이슈를 별도로 생성한다.

## Related Docs

- `Docs/product-specs/analytics-events.md`
- `Docs/product-specs/growth-scorecard.md`
- `Docs/security-privacy.md`
- `Docs/product-specs/onboarding-healthkit-conversion-experiments.md`
- `Docs/product-specs/sign-in-onboarding-healthkit.md`
- `Docs/product-specs/hydration-logging.md`
- `Docs/product-specs/routine-notifications.md`
- `Docs/product-specs/challenge-insight.md`

## References

- PostHog Funnels: https://posthog.com/docs/product-analytics/funnels
- PostHog Trends: https://posthog.com/docs/product-analytics/trends/overview
- PostHog Events and Activity: https://posthog.com/docs/data/events
