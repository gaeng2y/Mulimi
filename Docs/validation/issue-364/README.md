# #364 루틴 알람 복구 검증

2026-12-15 07:42~07:48 KST, Xcode 27.2 (27B52), iOS 27.2 iPhone 17 시뮬레이터(`6A87000A-E92C-4303-92C5-5A6EF0674AF0`)에서 확인했다. 수정 전은 `develop@f0b06b4`, 수정 후는 같은 커밋에 #364 변경을 적용한 작업 트리다.

## 마지막 루틴 삭제와 복구 실패

검증 전용 앱(`local.mulimi.recoveryqa`, 빌드 1, 한국어)에 실제 ProfileRoutineView, ViewModel, UseCase, Repository, 앱 전용 UserDefaults를 연결했다. 알람 데이터 소스 대역은 권한을 허용하고 첫 두 번의 스케줄 변경 요청에 `scheduleFailed`를 던진다. 첫 실패 이후에는 실제 예약이 저장 목록과 일치하지 않는 상태를 반환한다. 이후 재예약이 성공하면 일치 상태로 바뀐다.

1. 월요일 오전 8시 ‘아침 루틴’ 한 개를 활성화하고 루틴 목록을 연다.
2. 루틴 행을 왼쪽으로 끝까지 밀어 삭제한다. 후보 목록 반영과 이전 예약 복구가 모두 실패한다.
3. 오류창의 ‘확인’을 누른다. 실제 알람을 확인할 수 없으므로 저장된 루틴을 활성으로 확정하면 안 된다.

| 단계 | 수정 전 | 수정 후 |
| --- | --- | --- |
| 오류 안내 | [삭제 실패만 표시](before-error.png) | [삭제·예약·복구 실패 안내](after-error.png) |
| 오류창을 닫은 뒤 | [활성 1개로 표시](before-list.png) | [확인 필요와 알람 다시 설정 표시](after-list.png) |

수정 후 ‘알람 다시 설정’을 누르면 [활성 1개](after-recovered.png)가 표시된다. 다시 같은 행을 왼쪽으로 밀면 [목록이 비어 있다](after-deleted.png). 검증 앱의 AnalyticsUseCase 대역으로 이벤트 횟수와 호출 당시 저장 목록 개수를 기록했다. 첫 삭제 실패와 복구 직후의 누적 이벤트는 각각 0건이었다. 재삭제 후 UserDefaults 반영을 기다려 다시 읽은 값은 이벤트 1건, 이벤트 발생 시점의 루틴 0개였다.

## 회귀 검증

- Data 테스트에서 AlarmManager 대역으로 마지막 삭제·전체 비활성화, 취소 직전 사라진 알람, 재조회 실패, 일부 취소 실패, 잔여 알람, 예약 및 복구 실패, 시각 불일치, 저장 미반영을 검증했다.
- Presentation 테스트에서 복구 실패 후 화면 재진입, 복구 재시도 실패와 성공, 비활성화 편집 유지, 권한 승인 후 재확인을 검증했다.
- 시뮬레이터 테스트는 Routine 52개, Account 42개, Hydration 178개가 통과했다. 앱 빌드와 린트, 아키텍처 검사도 통과했다.

```sh
make lint
make arch-check
sim=6A87000A-E92C-4303-92C5-5A6EF0674AF0
for scheme in RoutineImplement AccountImplement HydrationImplement; do
  xcodebuild test -workspace Mulimi.xcworkspace -scheme "$scheme" \
    -destination "platform=iOS Simulator,id=$sim" -parallel-testing-enabled NO \
    -resultBundlePath "/private/tmp/mulimi364/${scheme}2.xcresult"
done
xcodebuild build -workspace Mulimi.xcworkspace -scheme Mulimi -destination "platform=iOS Simulator,id=$sim"
```

로컬 검증 앱과 빌드 로그, 결과 번들은 `/private/tmp/mulimi364/`에 보관했다. 화면 캡처는 검증 앱에서 `xcrun simctl io "$sim" screenshot`으로 저장했다.

## 미검증

실기기 AlarmKit 자체에서 취소 오류를 재현하거나 알람이 울리는 시점까지 확인하지 않았다. 실기기에서는 권한 허용 후 여러 요일의 루틴을 편집·비활성화·삭제하고 앱을 다시 열어 예약 목록 및 실제 알림 동작을 대조해야 한다.
