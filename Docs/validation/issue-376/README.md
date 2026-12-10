# 홈 화면 위젯의 수분 기록 조회 (#376)

일반 위젯에 간헐적으로 오류가 뜨고 앱을 열면 기록이 다시 보인다는 제보다. 발생 당시 기기 로그가 없어 원인은 특정하지 못했다. 다음 검증은 한 번 읽은 합계를 두 번째 조회 실패로 버리는 경로와 위젯 확장의 HealthKit 설정을 다룬다.

## 시뮬레이터 재현

Xcode 27.2 (27B52), Tuist 4.206.0, iOS 27.2의 전용 iPhone 17e 시뮬레이터(`F115A85D-229F-49FA-AE66-982549FF5AC4`)에서 홈 화면의 작은 위젯을 사용했다. 기준 커밋은 `0148417`이다.

1. 이 비교에는 당시 모듈 구조의 기준 커밋 `0148417`과 수정 커밋 `8aa1856`을 사용한다. 각 버전에 이 폴더의 `one-read.patch`를 `git apply`로 적용한다. 기준 커밋에는 패치를 별도로 가져온다.
2. Debug 앱을 빌드·설치하고 한 번 실행한다. 홈 화면에서 앱 아이콘을 길게 눌러 작은 위젯으로 바꾼다. 패치는 위젯을 갱신할 때마다 첫 섭취량 조회에 500mL를 반환하고, 같은 갱신의 두 번째 조회에서 오류를 던진다.
3. 같은 시뮬레이터에서 수정본에 동일한 패치를 적용해 다시 빌드·설치한다. 앱을 열었다가 홈 화면으로 돌아가 같은 위젯을 확인한다.

| 빌드 | 홈 위젯에서 관찰한 결과 |
| --- | --- |
| 수정 전 · 위젯 Debug 바이너리 SHA-256 `bcf4c33f419a` | 처음 얻은 500mL를 숨기고 오류와 앱 열기 안내를 표시했다. [수정 전 화면](before-second-read.png) |
| 수정 후 · `d3883899fb33` | 같은 조건에서 500mL, 2잔, 남은 6잔과 마시기 버튼을 표시했다. [수정 후 화면](after-second-read.png) |

이 비교는 조회 실패를 주입한 결과다. 패치를 걷어낸 뒤 시뮬레이터 앱 빌드와 RoutineDomain 테스트 13건, 서명 없는 기기용 Release 빌드를 통과했다. 제품 코드에서 실제 조회 오류와 자정 만료는 기존 오류 분기를 사용한다.

오류 주입을 끄고 같은 시뮬레이터의 HealthKit에 테스트용 물 샘플 500mL와 125mL를 저장했다. 일반 홈 위젯은 수정본에서 625mL를 표시했다. 기준 빌드를 다시 설치한 뒤에도 홈 화면에 625mL가 보였다. 잠금이 풀린 이 조건에서 사용자 제보가 자연 발생하지는 않았다. [수정본의 HealthKit 조회 화면](after-healthkit.png)

## HealthKit 서명 확인

기존 기기용 빌드의 내장 `WidgetExtension.appex`를 `codesign -d --entitlements -`로 검사했을 때 앱 본체에만 `com.apple.developer.healthkit`이 있었다. 수정 후 Xcode가 생성한 위젯의 시뮬레이터 entitlement에는 해당 키가 `true`다.

12월 5일에는 로컬 위젯 프로파일에 HealthKit이 없어 기기용 서명이 실패했다. **12월 10일 재검증은 통과했다.** iPhone용 Debug 2.8.0 (20261210095258)의 내장 `WidgetExtension.appex`에 대해 `codesign --verify --deep --strict`가 성공했다. `codesign --display --entitlements - --xml`로 읽은 확장 서명과 `security cms -D -i`로 읽은 내장 프로파일의 `Entitlements`에서 모두 `com.apple.developer.healthkit = true`를 확인했다. 위젯 실행 파일 SHA-256은 `d5231f55cd7a71a3538a8114b1d0f4d1231cf5038ef2251eddd42c5bfc57571b`이다.

## 조회 실패 로그 검증 · 12월 10일

iPhone 17e / iOS 27.2 시뮬레이터에서 HealthKit entitlement가 없는 전용 테스트 앱으로 실제 `HealthKitQuantityStore.samples`를 호출했다. 동일한 테스트 앱과 쿼리로 프레임워크만 교체해 비교했다.

| 검증 대상 | 관찰 결과 |
| --- | --- |
| 기준 `8522041` | 시스템 로그에서 권한 누락 오류 `com.apple.healthkit / 4`가 발생했다. 앱의 공통 저장소는 이를 `internalError`로 변환했고 앱 로그에 원본 코드가 없었다. |
| 수정본 | 같은 시스템 오류 직후 앱 로그에 `HealthKitSampleQuery → Query failed: domain=com.apple.healthkit code=4`가 기록됐다. 기존 오류 반환 경로는 유지된다. |
| 실제 일반 위젯 | 서명한 시뮬레이터 앱을 설치한 뒤 홈 화면의 물리미 아이콘을 작은 위젯으로 바꿨다. 위젯 확장의 라이브 로그에서 `WidgetTimeline → family=systemSmall available=true`와 [홈 화면](diagnostic-home-widget.png)을 확인했다. |

코드 4는 테스트 앱에 의도적으로 누락한 권한 때문에 발생했다. 제보 기기의 오류 코드는 아직 모른다. `available`은 해당 갱신에서 위젯이 일반 항목을 만들었는지를 나타낸다. HealthKit 읽기 권한이나 화면에 실제로 반영된 시각은 이 값만으로 판정할 수 없다.

## 실기기 잠금·해제 확인 · 미검증

12월 10일 Xcode에서 테스트에 사용할 수 있는 실물 iPhone이 없어 잠금 후 복구를 관찰하지 못했다. 다음 확인 결과를 #376에 기록한다.

1. 위 버전 이상의 진단 빌드를 설치하고 일반 홈 위젯을 추가한다. 잠금 해제 상태에서 오늘 기록이 표시되는지 확인한다. Mac 콘솔에서 iPhone을 선택해 정보 메시지를 포함한 라이브 로그 수집을 시작한다. 프로세스는 `WidgetExtension`, 서브시스템은 `gaeng2y.DrinkWater`로 필터링한다.
2. 기기를 잠그고 `WidgetTimeline`에서 `family=systemSmall` 갱신이 실제로 있었는지 확인한다. 오류가 발생하면 같은 시각의 `HealthKitSampleQuery` 도메인과 숫자 코드만 기록한다. 15분은 갱신 요청 간격이며 실제 실행 시각은 WidgetKit이 정한다. 갱신을 관찰하지 못한 구간은 미관찰로 남긴다.
3. 잠금을 해제하고 **앱을 열기 전에** 홈 위젯의 오류 또는 정상 표시와 다음 타임라인 갱신 시각을 기록한다. 이후 앱을 열고 홈 화면에 돌아와 같은 항목을 다시 관찰한다. 잠금 해제, 타임라인 생성, 화면 복구, 앱 실행의 순서를 비교한다. 재현 시 섭취량·샘플·전체 기기 로그를 이슈에 첨부할 필요는 없다.
