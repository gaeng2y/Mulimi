# #365 손상된 루틴 저장값 보존 검증

2026-12-16 KST에 Xcode 27.2 (27B52), iOS 27.2 iPhone 17 시뮬레이터(`6A87000A-E92C-4303-92C5-5A6EF0674AF0`)에서 확인했다. 수정 전은 `develop@f0b06b4`, 수정 후는 같은 커밋에 #365 변경을 반영한 작업 트리다.

## 재현과 재시도

전용 앱(`local.mulimi.storageqa`, 빌드 1, 한국어)에 실제 ProfileRoutineView, ViewModel, UseCase, Repository와 앱 전용 UserDefaults 저장소를 연결했다. 알림은 권한을 허용하고 스케줄 변경 호출 횟수를 세는 대역을 사용했다. 하단 QA 버튼과 판정 문구는 검증 앱에만 있다.

1. 전용 앱의 `hydrationRoutines` 키에 잘린 JSON을 Data로 넣고 루틴 화면을 연다. 읽을 수 없다는 안내가 나와야 한다.
2. 두 빌드에서 ‘QA 저장 시도’를 누른다. 이 버튼은 화면의 입력 제한과 별개로 Repository에 월요일 10시 비활성 루틴 한 개를 직접 저장해 본다. 저장 결과, 원본과의 바이트 일치 여부, 예약 호출 수를 확인한다.
3. 수정 빌드에서 ‘QA 정상 데이터 주입’으로 월요일 8시 활성 루틴 한 개가 담긴 정상 데이터를 넣고, 실제 화면의 ‘루틴 다시 불러오기’를 누른다.

| 경로 | 수정 전 | 수정 후 |
| --- | --- | --- |
| 손상값 조회 | [미설정으로 표시](before-read.png) | [오류 안내와 재조회, 추가 비활성화](after-read.png) |
| 비활성 루틴 저장 시도 | [저장 성공, 원본 변경, 예약 호출 1회](before-write.png) | [저장 차단, 원본 보존, 예약 호출 0회](after-write.png) |
| 정상값으로 교체 후 재조회 | 해당 없음 | [기존 루틴 1개 표시, 추가 가능](after-retry.png) |

재조회는 손상된 값을 자동 수리하지 않는다. 정상값 교체는 재조회 성공 경로를 확인하기 위한 검증용 조작이다.

## 자동 검증

- 독립된 UserDefaults suite에서 키 미설정, 빈 배열, 정상 왕복, 손상된 JSON, 잘못된 값 타입과 지원하지 않는 형태를 검사했다. 원본 바이트 보존과 예약 미호출, 예약 도중 손상된 경우 이전 알람 복구도 확인했다.
- 루틴 화면, 추천, 다음 행동, 수행률, 홈 수분 기록, 스타터 플랜, 챌린지와 회원 탈퇴의 오류 전파 및 재시도를 검사했다.
- Routine 50개, Account 43개, Hydration 180개, Challenge 20개 테스트가 통과했다. 시뮬레이터 앱 빌드와 린트, 아키텍처 검사도 통과했다.

```sh
make lint
make arch-check
git diff --check
sim=6A87000A-E92C-4303-92C5-5A6EF0674AF0
for scheme in RoutineImplement AccountImplement HydrationImplement ChallengeImplement; do
  xcodebuild test -workspace Mulimi.xcworkspace -scheme "$scheme" \
    -destination "platform=iOS Simulator,id=$sim" -parallel-testing-enabled NO \
    -resultBundlePath "/private/tmp/mulimi365/${scheme}1.xcresult"
done
xcodebuild build -workspace Mulimi.xcworkspace -scheme Mulimi -destination "platform=iOS Simulator,id=$sim"
```

검증 앱, 로그와 테스트 결과 번들은 로컬 `/private/tmp/mulimi365/`에 보관했다. 화면은 `xcrun simctl io "$sim" screenshot`으로 캡처했다. 실기기 AlarmKit 발화, 실제 사용자 저장값의 손상 빈도는 검증하지 않았다.
