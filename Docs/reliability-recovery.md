# Reliability Recovery

Mulimi의 HealthKit, 알림, Widget, Watch 실패 상황을 같은 기준으로 처리하기 위한 운영 문서다. 제품별 세부 요구는 `Docs/product-specs/`가 맡고, 이 문서는 복구 판단 기준과 source of truth를 정한다.

## Goals

- 권한 거부, 기록 실패, timeline 지연, 앱/워치 데이터 불일치 상황에서 사용자 안내 기준을 통일한다.
- HealthKit 문제를 로컬 hydration 원장으로 덮지 않는다.
- Widget/Watch가 앱과 다른 수분 계산 규칙을 만들지 않게 한다.
- 구현에서 즉시 메워야 할 누락은 후속 GitHub issue로 분리한다.

## Non-Goals

- HealthKit source of truth 변경
- Widget/Watch 전용 수분 단위 규칙 추가
- 복구 로직 대규모 재구현
- 사용자 문구의 최종 카피 관리

## Source Of Truth

| Concern | Source of truth | Recovery rule |
| --- | --- | --- |
| 수분 섭취 기록 | `HealthKit` | 실패해도 SwiftData/UserDefaults hydration 원장을 만들지 않는다. 다시 읽기 또는 다시 기록으로 복구한다. |
| 신체 정보 | `HealthKit` | 권한이 없거나 읽기 실패 시 직접 입력 플로우로 대체하지 않는다. 권한 복구를 안내한다. |
| 목표 수분량 | `iCloud KVS + App Group UserDefaults mirror` | KVS에 양수 값이 있으면 mirror를 갱신하고, KVS가 비어 있으면 local mirror의 양수 값을 KVS로 올린다. 둘 다 없으면 기본 목표를 사용한다. |
| `mainIcon` | App Group `UserDefaults` | 앱과 위젯이 같은 설정을 본다. `mainAppearance`를 복구 경로로 되살리지 않는다. |
| 수분 단위와 다음 액션 | `HydrationServing`, `HydrationNextActionGuide` | 앱, Widget, Watch가 같은 Domain 규칙을 재사용한다. |
| 루틴 알림 | 저장된 루틴 + AlarmKit 권한/스케줄 | 활성 루틴은 알림 권한과 스케줄 상태를 함께 봐야 한다. |

## Recovery Principles

- 사용자에게는 원인보다 다음 행동을 먼저 보여준다: 권한 요청, 설정 이동, 다시 시도, 앱 열기, 입력값 조정.
- 시스템 오류는 Data layer에서 기록하고, View/ViewModel은 사용자에게 필요한 상태와 CTA만 노출한다.
- 목표 초과 차단은 오류가 아니다. 기록 전에 막고, 남은 용량 또는 목표 조정을 안내한다.
- Widget timeline reload는 best-effort다. Widget이 늦게 갱신돼도 앱/HealthKit 기준을 바꾸지 않는다.
- Watch는 자체 계산 규칙을 만들지 않는다. HealthKit 기록과 목표 mirror를 다시 읽어 앱과 수렴시킨다.
- 전역 push 복구는 `ContentView + AppCoordinator` 흐름을 사용한다.

## Failure Matrix

| Failure type | User guidance | System handling | Retry / CTA | Data rule |
| --- | --- | --- | --- | --- |
| HealthKit 최초 권한 미결정 | 온보딩 뒤 HealthKit 권한 게이트에서 필요한 접근을 설명한다. | `HealthKitPermissionGateView`가 `notDetermined` 상태에서 권한 요청 CTA를 제공한다. | 권한 요청 | 권한 승인 전에는 HealthKit 기록/집계를 원본처럼 표시하지 않는다. |
| HealthKit 권한 거부 또는 철회 | 물 기록과 신체 정보 동기화가 제한됐음을 설명하고 설정 이동을 제안한다. | 앱 활성화 시 상태를 다시 읽고, `sharingDenied`면 게이트를 유지한다. | 설정 이동, 상태 새로고침 | 로컬 hydration 원장이나 직접 신체 정보 입력으로 대체하지 않는다. |
| HealthKit 읽기 실패 | 실패 안내와 다시 불러오기를 제공한다. 같은 날짜·기간의 마지막 정상 값만 안내와 함께 유지한다. | Data → Domain은 오류를 던진다. 기간 일부 실패도 전체 결과 실패로 처리하며 파생 통계·배지를 갱신하지 않는다. | 다시 불러오기 | 화면 메모리 이외에 조회값을 보관하지 않는다. 빈 결과로 권한 거부를 추정하지 않는다. |
| HealthKit 기록 실패 | 기록이 완료되지 않았음을 알리고 다시 시도를 제공한다. 권한 철회가 원인이면 설정 이동을 제공한다. | 기록 결과가 확인되기 전에는 성공 analytics, undo, timeline reload를 성공 처리로 간주하지 않는다. | 다시 시도, 설정 이동 | 실패한 기록을 로컬에 보류 저장하지 않는다. |
| 오늘 목표 초과 기록 | 남은 용량 또는 목표 달성 상태를 안내한다. | 앱/Widget AppIntent/Watch 모두 기록 전에 차단한다. | 입력량 조정, 목표 변경 | 초과 샘플을 HealthKit에 쓰지 않는다. |
| 최근 기록 되돌리기 또는 개별 삭제 실패 | 삭제되지 않았음을 안내하고 다시 시도할 수 있게 한다. | 앱이 생성한 HealthKit 샘플만 삭제 대상이다. 외부 앱/건강 앱 샘플은 삭제하지 않는다. | 다시 시도 | 삭제 실패 시 목록과 오늘 합계는 HealthKit 재조회 결과를 따른다. |
| Widget 조회 실패 또는 timeline 지연 | 조회 오류 entry는 합계 대신 앱 열기 안내를 표시한다. | 실패·자정 만료 entry에서 기록 버튼을 숨긴다. 15분 또는 자정에 갱신을 요청하며 실제 갱신 시각은 OS가 결정한다. | 앱 열기 | entry는 HealthKit 기록·목표 mirror·공용 Domain 규칙으로 다시 만든다. 전날 합계를 새 날짜에 재사용하지 않는다. |
| Watch 기록 실패 | 기록이 반영되지 않으면 Watch snapshot을 다시 읽고 앱 또는 건강 앱 기준과 맞춘다. | Watch는 HealthKit 저장 실패를 별도 로컬 원장으로 보정하지 않는다. | 다시 시도, 앱에서 권한 확인 | Watch 수분 기록 원본도 HealthKit이다. |
| Watch/App Group 목표 불일치 | 앱/Watch가 서로 다른 목표를 보이면 다음 refresh에서 KVS와 App Group mirror를 다시 동기화한다. | KVS 양수 값이 우선이고, 없으면 local mirror 양수 값을 KVS로 올린다. | 앱 재진입, Watch 재진입 | 목표량은 `iCloud KVS + App Group UserDefaults mirror` 정책을 따른다. |
| 루틴 저장값 조회 실패 | 기존 데이터를 보호하기 위해 변경을 중단했다고 알린다. | 원본을 보존하고 루틴 저장·삭제, 알람 재예약, 탈퇴를 중단한다. | 루틴 다시 불러오기 | 재조회가 성공할 때까지 빈 목록으로 추천·스타터 단계를 계산하지 않는다. [복구 정책](product-specs/routine-notifications.md#루틴-저장값을-읽을-수-없을-때-365) |
| 알림 권한 미결정 | 루틴 저장 전 권한 요청 필요성을 설명한다. | 활성 루틴 저장 시 권한 상태를 먼저 확인한다. | 권한 요청 | 루틴 저장소는 UserDefaults JSON이고, 알림 스케줄은 활성 루틴에서 재구성한다. |
| 알림 권한 거부 | 루틴을 만들 수는 있지만 활성 알림은 동작하지 않음을 설명하고 설정 이동을 제공한다. | 권한 거부 상태에서 활성 루틴 저장을 시도하면 설정 이동 prompt로 분기한다. | 설정 이동, 알림 없이 저장 | 활성 알림 상태와 루틴 표시가 어긋나지 않아야 한다. |
| 알림 스케줄 실패 | 저장 또는 변경이 완료되지 않았음을 안내한다. | 저장소 커밋 전에 후보 스케줄을 먼저 재구성하고, 실패하면 이전 활성 루틴 스케줄 복구를 시도한 뒤 저장을 중단한다. | 다시 시도, 알림 없이 저장 | 저장된 루틴과 AlarmKit 스케줄 상태가 일치해야 한다. |
| 루틴 알람 취소 실패 | 삭제·비활성화가 끝나지 않았음을 안내한다. | 오류 후 재조회에서 해당 ID가 사라진 경우만 계속한다. 취소 후 잔여 알람이 있거나 조회할 수 없으면 변경을 중단한다. | 같은 작업 다시 시도 | 마지막 알람도 예외 없이 확인한다. |
| 이전 루틴 알람 복구 실패 또는 예약 불일치 | 프로필과 목록에 ‘확인 필요’를 표시하고 다음 알람 안내를 보류한다. | 저장 목록은 유지한다. 화면 진입과 앱 활성화 시 권한과 실제 예약을 재확인한다. | 필요 시 권한 허용 후 ‘알람 다시 설정’ | 복구는 저장된 루틴 기준이다. 실패한 삭제나 편집을 다시 적용하려면 별도로 요청한다. |

## 저장 결과와 조회 결과

HealthKit 쓰기 성공 여부와 이후 화면 새로고침 성공 여부는 별개다. 쓰기 성공 후 조회만 실패하면 성공 피드백·분석·위젯 갱신을 유지하고 조회 실패 안내를 추가한다. 재시도는 읽기만 한다. Watch의 `WatchHydrationMutationResult.snapshot == nil`은 후속 조회 실패이며 `writeResult`의 성공을 바꾸지 않는다.

저장 전 조회 오류는 목표 초과 검사에 0을 공급하지 않고 쓰기를 중단한다. 실제 API 오류만 실패로 구분하며, HealthKit의 정상 빈 결과로 읽기 권한 상태를 추론하지 않는다.

## Current Implementation Notes

- HealthKit 권한 게이트는 거부 상태에서 설정 이동과 상태 새로고침을 제공한다.
- 메인 수분 기록은 HealthKit 쓰기 성공 후 성공 이벤트·Widget 갱신을 실행한다. undo 대상은 후속 조회 또는 읽기 재시도가 성공한 뒤에 제공한다.
- 기록 삭제, 목표/아이콘 변경 후 Widget timeline reload를 호출한다.
- AppIntent는 선택된 기록량, Watch는 기본 1잔 기준으로 목표 초과를 차단한다.
- AppIntent와 Watch는 HealthKit 저장 실패를 조용한 성공으로 처리하지 않고 실패 안내를 반환한다.
- Watch 목표량은 KVS를 먼저 보고 App Group mirror를 보정한다.
- Watch 최근 기록 취소는 저장 완료 시 전달받은 UUID만 사용하고 삭제 건수가 1일 때만 성공으로 처리한다. 실패·이미 삭제된 대상은 전체 초기화로 대체하지 않는다.
- Watch 전체 삭제는 상태 화면에서 대상 날짜·앱 소유 범위를 확인한 뒤 실행한다. 취소·닫기는 쓰기를 수행하지 않고, 확인 중 날짜가 바뀌면 현재 기록을 다시 읽고 새 날짜를 재확인한다. 삭제 실패는 기존 스냅샷과 취소 상태를 유지한다. [제품 정책](product-specs/hydration-logging.md#watch-today-record-deletion-351)을 따른다.
- 루틴 알림은 권한 상태에 따라 권한 요청, 설정 이동, 알림 없이 저장으로 분기한다.
- 루틴 변경은 AlarmKit 예약과 저장 목록의 재조회까지 성공해야 성공 이벤트를 보낸다. 실패하면 이전 예약을 복구하고 최초 실패와 복구 실패를 함께 전달한다. [오류 주입 검증](validation/issue-364/README.md)

## Follow-Up Issues

현재 문서 기준과 구현 사이에 추적 중인 즉시 보강 후속은 없다.

## QA Scenarios

- 첫 조회 오류는 0ml·빈 통계 대신 오류와 재시도를 표시한다. 정상 빈 결과는 0ml로 표시한다.
- 같은 날 새로고침 실패는 이전 값을 유지하고, 다음 날 또는 다른 기록 기간의 실패는 이전 범위 값을 숨긴다.
- 기간 일부 조회 실패는 이전 통계를 보존하고 목표 추천 생성·배지 저장·스타터 완료를 진행하지 않는다.
- 저장 전 조회 실패는 쓰기 횟수 0, 저장 후 조회 실패와 재시도는 쓰기 횟수 1을 유지한다.
- Watch 초기화 성공 후 조회가 실패해도 조회 재시도로 초기화를 반복하지 않는다.
- Widget 조회 실패·자정 만료는 합계와 기록 버튼을 숨기며 앱 기록 화면을 연다.

- HealthKit 권한을 거부한 뒤 앱을 재진입하면 권한 게이트가 유지되고 설정 이동 CTA가 보인다.
- HealthKit 권한을 설정에서 다시 허용한 뒤 앱으로 돌아오면 상태 새로고침 후 메인 화면에 진입한다.
- 목표까지 남은 양보다 큰 커스텀 용량을 입력하면 HealthKit 쓰기 전에 차단된다.
- HealthKit 저장 실패가 발생하면 앱은 실패 안내를 보여주고 성공 analytics, undo, Widget timeline reload를 실행하지 않는다.
- AppIntent/Watch의 HealthKit 저장 실패는 성공 메시지나 성공 상태 갱신으로 표시되지 않는다.
- 앱에서 수분 기록 또는 삭제 후 Widget이 늦게 갱신돼도 앱 화면의 오늘 합계가 HealthKit 기준으로 유지된다.
- Watch에서 기본 1잔을 기록한 뒤 앱이 HealthKit을 다시 읽으면 같은 오늘 합계로 수렴한다.
- 알림 권한이 `notDetermined`이면 활성 루틴 저장 전에 권한 요청 prompt가 나온다.
- 알림 권한이 `denied`이면 설정 이동 또는 알림 없이 저장 흐름으로 분기한다.

## Related Docs

- `ARCHITECTURE.md`
- `Docs/product-specs/hydration-logging.md`
- `Docs/product-specs/routine-notifications.md`
- `Docs/skills/healthkit-flow.md`
- `Docs/skills/widget-watch-integration.md`
- `Docs/exec-plans/tech-debt-tracker.md`
