# #363 루틴 동시 변경 검증

2026-12-13에 Xcode 27.2, iPhone 17 시뮬레이터(iOS 27.2, `6A87000A-E92C-4303-92C5-5A6EF0674AF0`)에서 검증했다. 수정 전은 `develop@81448ed`, 수정 후는 같은 커밋에 #363 변경을 반영한 작업 트리다.

## 두 행을 연달아 삭제

전용 검증 앱(`local.mulimi.routineqa`, 빌드 1)에 실제 `ProfileRoutineView`, ViewModel, UseCase, Repository와 UserDefaults 저장소를 연결했다. 알림 권한은 허용 상태로 설정했다. 알람 대역은 첫 번째 예약만 continuation으로 멈춘다. 화면 하단의 ‘QA 예약 재개’는 대역을 재개하는 검증용 버튼이다.

1. 매주 월요일 8시 A, 9시 B, 10시 C를 활성 상태로 저장한다.
2. A를 왼쪽으로 끝까지 밀어 삭제하고 첫 예약을 대기시킨다. B도 왼쪽으로 밀어 삭제한다.
3. 첫 예약을 재개한 뒤 목록에 C만 남는지 확인한다.

| 시점 | 수정 전 | 수정 후 |
| --- | --- | --- |
| 두 번째 삭제 요청 직후 | [A와 C만 표시](before-pending.png) | [A와 B에 삭제 중 표시](after-pending.png) |
| 첫 예약 재개 후 | [B가 다시 나타나 B와 C가 남음](before-final.png) | [C만 남음](after-final.png) |

## 저장소와 화면 상태

`RoutineMutationTests`는 각 시나리오마다 별도 UserDefaults와 두 UseCase를 사용한다. 첫 예약 또는 복구를 정지하고 두 번째 요청을 시작한 뒤 정지를 푼다. 저장 목록과 알람 대역의 최종 활성 목록을 각각 비교한다.

- 수정 전 구현에 두 삭제, 생성과 삭제, 수정과 삭제, 연속 저장, 복구 중 삭제를 적용했을 때 다섯 경우 모두 실패했다. 복구 중 삭제에서는 저장 목록은 맞았지만 뒤늦은 복구가 활성 알람을 덮어썼다.
- 수정 후에는 위 다섯 경우와 예약 실패 직전의 추가 삭제까지 여섯 경우가 통과했다. 화면 상태 테스트는 저장 전 권한 확인에서의 중복 요청, 중복 삭제, 실패 후 재시도를 검사한다.

```sh
xcodebuild test -workspace Mulimi.xcworkspace -scheme RoutineImplement \
  -destination 'platform=iOS Simulator,id=<SIM_ID>' -parallel-testing-enabled NO
```

RoutineImplement 43개와 AccountImplement 42개가 통과했고 Mulimi 시뮬레이터 빌드도 성공했다.

실기기 AlarmKit의 실제 알람 전달과 기기 부하에 따른 응답 시간은 미검증이다.
