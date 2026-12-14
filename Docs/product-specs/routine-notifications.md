# Routine Notifications

## Goal

사용자가 원하는 시간대에 물 마실 리마인더를 설정하고, 권한 상태에 따라 다음 행동을 이해할 수 있게 한다.

## Product Rules

- 루틴은 사용자가 직접 추가, 수정, 삭제할 수 있다
- 루틴 화면은 최근 기록 기반 추천 루틴을 제안할 수 있다
- 알림 권한이 없으면 저장 전 또는 저장 후 적절한 안내를 제공한다
- 인사이트 루틴 카드의 복구 CTA는 권한 상태에 따라 루틴 수정/생성, 권한 요청, 설정 이동으로 분기한다
- 인사이트 주간 코칭의 루틴 CTA도 같은 권한 분기를 사용한다
- 시스템 권한 팝업과 앱 내부 안내 문구는 현재 로컬라이제이션 톤을 따른다
- 루틴이 비활성화되면 해당 스케줄의 알림도 반영돼야 한다
- 회원 탈퇴 시 모든 루틴을 삭제하고 AlarmKit 알람을 취소한다. 루틴 정리가 실패하면 탈퇴를 진행하지 않는다(#362)

## Permission States

- `notDetermined`
  - 권한 요청 CTA를 제공한다
- `denied`
  - 설정 이동 CTA를 제공한다
- `authorized`
  - 별도 차단 없이 루틴을 저장하고 스케줄링한다

## Data Expectations

- 현재 루틴 저장소는 `UserDefaults` JSON
- 앱의 루틴 편집과 계정 탈퇴는 같은 `RoutineRepository` 인스턴스를 사용한다. 저장·삭제 요청은 대기열에 들어온 순서대로 처리한다. 권한 확인, 최신 목록 조회, 알람 재예약, 저장 또는 이전 알람 복구가 끝나야 다음 변경이 시작된다. 대기 중 취소된 요청은 차례가 오면 변경을 건너뛴다.
- 편집 화면은 권한 확인부터 저장이 끝날 때까지 진행 상태를 표시하고 중복 저장과 편집을 막는다. 목록에서는 삭제 중인 행만 잠그며 다른 행의 삭제도 요청할 수 있다. 삭제에 실패하면 해당 행을 다시 조작할 수 있다. [동시 변경 검증 기록](../validation/issue-363/README.md)
- 알림 스케줄은 저장된 활성 루틴 기준으로 재구성한다
- 활성 루틴 저장/수정/삭제는 후보 스케줄 재구성이 성공한 뒤 저장소를 커밋한다
- 스케줄 재구성 실패 시 저장된 루틴은 이전 상태를 유지하고, 이전 활성 루틴 스케줄 복구를 시도한다
- 추천 루틴은 최근 `HealthKit` 기록과 현재 활성 루틴을 바탕으로 계산한다
- 루틴 수행률 인사이트는 저장된 루틴 시각과 `HealthKit` 기록 시각을 같은 Domain 매칭 규칙으로 비교한다
- 놓친 루틴 복구 CTA의 즉시 기록은 `DrinkWaterUseCase` 기본 기록 경로를 사용하고, 알림/루틴 CTA는 전역 `ContentView + AppCoordinator` push로 루틴 화면에 연결한다
- 주간 코칭에서 놓친 기존 루틴은 기존 루틴 수정으로, 기록 기반 빈 시간대는 새 루틴 생성으로 연결한다

## 루틴 저장값을 읽을 수 없을 때 (#365)

| `hydrationRoutines` 상태 | 저장소의 조회 결과 | 후속 처리 |
| --- | --- | --- |
| 키 없음 | `nil` | 최초 사용으로 간주하고 새 루틴을 저장할 수 있다. |
| JSON 빈 배열 | `[]` | 저장된 루틴이 없는 정상 상태다. |
| 기존 형식의 루틴 배열 | 디코딩한 목록 | 시각과 제목 기준으로 정렬해 사용한다. |
| 깨진 JSON, 빈 바이트 | `corruptedData` | 원본을 보존하고 변경을 차단한다. |
| Data가 아닌 값, 배열이 아닌 JSON, 현재 모델과 호환되지 않는 항목 | `unsupportedFormat` | 일부 항목만 골라 저장하지 않고 전체 원본을 보존한다. |

- Repository는 조회에 성공한 경우에만 미설정을 빈 목록으로 바꾼다. 루틴을 읽을 수 없으면 생성·수정·삭제와 알람 재예약을 시작하지 않는다. 예약 도중 값이 손상되면 쓰기 직전 다시 확인해 저장을 중단하고 직전 정상 목록으로 알람 복구를 시도한다.
- 프로필과 루틴 화면은 조회 오류를 표시한다. 편집 중이면 초안을 유지한다. ‘루틴 다시 불러오기’는 현재 저장값을 재조회한다. 성공하면 편집과 저장을 다시 허용한다. 자동 초기화나 손상 데이터 복구는 수행하지 않는다.
- 홈에서는 수분 기록과 루틴 안내의 오류를 구분한다. 스타터 플랜은 단계 판정을 보류한다. 추천·주간 수행률·개인화 챌린지는 조회 실패를 전달하고 회원 탈퇴는 루틴 정리 전에 중단한다.
- 제목·원본 JSON·디코딩 오류의 세부 내용은 오류 안내, 로그, 분석 이벤트에 담지 않는다. [오류 주입과 재시도 검증](../validation/issue-365/README.md)

## 취소 확인과 복구 (#364)

- AlarmKit은 현재 루틴만 사용한다. 기존 알람을 모두 취소하고 남은 알람이 없는지 확인한다. 취소 요청이 오류를 반환하면 다시 조회해 해당 ID가 사라졌을 때만 계속한다.
- 마지막 루틴 삭제와 전체 비활성화도 기대하는 알람 목록이 비었는지 확인한다. 활성 루틴은 루틴 ID와 요일에서 만든 알람 ID, 반복 요일, 시각을 대조한다. 같은 ID로 시간을 바꾼 경우도 구분한다.
- 취소·예약·검증·저장 중 실패하면 이전 활성 목록으로 예약을 되돌린다. 복구도 실패하면 두 단계의 오류를 보존한다. 저장 결과를 다시 읽어 일치한 경우에만 생성·수정·삭제 이벤트를 기록한다.
- 프로필과 루틴 화면을 불러올 때 저장된 루틴과 실제 예약을 대조한다. 조회만으로 알람을 변경하지 않는다. 권한이 부족하거나 예약을 확인할 수 없으면 활성 표시 대신 ‘확인 필요’를 표시하고, 오늘 루틴 가이드는 보류한다.
- 권한이 필요하면 기존 권한 요청 또는 설정 이동을 먼저 제공한다. ‘알람 다시 설정’은 저장·삭제와 같은 대기열에서 최신 저장 목록을 읽어 불일치할 때만 재예약한다. 복구 후에도 실패한 삭제·편집은 사용자가 다시 요청해야 한다. [수정 전후 화면과 검증 기록](../validation/issue-364/README.md)

## Related Code

- `Project/Features/Routine/Implement/Presentation/Sources/View/Profile/ProfileRoutineView.swift`
- `Project/Features/Routine/Implement/Presentation/Sources/View/Profile/RoutineEditorView.swift`
- `Project/Features/Routine/Implement/Presentation/Sources/ViewModel/ProfileRoutineViewModel.swift`
- `Project/Features/Routine/Implement/Domain/Sources/UseCase/RoutineRecommendationUseCaseImpl.swift`
- `Project/Features/Routine/Implement/Domain/Sources/UseCase/HydrationRoutineAdherenceUseCaseImpl.swift`
- `Project/Features/Routine/Implement/Data/Sources/DataSource/RoutineNotificationDataSource.swift`

## 수분 리마인더 바로 기록 (#321)

일일 UserNotifications 리마인더의 “마셨어요” 액션은 [수분 리마인더 정책](hydration-reminder-priming.md#notification-quick-logging-321)을 따른다. 이 문서의 AlarmKit 루틴과 권한·스케줄은 별도로 유지한다.

## Related Docs

- `ARCHITECTURE.md`
- `Docs/reliability-recovery.md`
- `Docs/skills/widget-watch-integration.md`
