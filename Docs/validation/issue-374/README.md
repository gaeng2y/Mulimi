# #374 섭취 탭 아이콘 검증

‘기록’과 ‘섭취’를 번갈아 눌러 탭의 아이콘, 라벨, 열린 화면을 확인했다.

| 조작 | 관찰 결과 | 화면 |
| --- | --- | --- |
| 변경 전 앱에서 ‘섭취’ 열기 | 선택된 ‘섭취’에 물병이 표시됐다. 접근성 트리의 심볼은 `waterbottle`이었다. | [변경 전](before.png) |
| 변경 후 앱에서 ‘기록’ 누르기 | 기록 화면이 열리고 미선택 ‘섭취’에 검은 물방울이 표시됐다. 접근성 트리에서 ‘섭취’의 선택 값은 `0`, 심볼은 `drop.fill`이었다. | [미선택](after-unselected.png) |
| ‘섭취’ 다시 누르기 | 선택된 ‘섭취’에 강조색 물방울이 표시됐다. 선택 값은 `1`, 심볼은 `drop.fill`이었다. 기존 섭취 화면에 오늘 섭취량과 ‘마시기’ 버튼이 보였다. | [선택](after-selected.png) |

## 재현 환경

- Mulimi 2.7.0 (38), Debug, 한국어. Xcode 27.2 (27B52), Tuist 4.206.0, iPhone 18 Pro, iOS 27.2 시뮬레이터 `043FEF74-0854-4689-8A18-2989B5445DA1`.
- 변경 전은 `0148417`에 [#362 QA 패치](../issue-362/qa-harness.patch)의 테스트 계정 준비 부분만 적용해 빌드했다. 전용 시뮬레이터에서 온보딩을 마치고 알림은 나중에 받기로 했으며 건강 권한을 허용했다. 수분 기록은 0건이었다.
- 변경 후는 `1236d4b`와 동일한 소스로 빌드해 같은 시뮬레이터에 덮어 설치했다. QA 패치와 테스트 계정 생성 옵션을 제거한 상태에서 기존 세션으로 실행했다.
- `tuist install`, `TUIST_MULIMI_CLOUD_ENABLED=0 tuist generate --no-open --configuration Debug` 후 XcodeBuildMCP의 `build_sim`으로 `Mulimi` 스킴을 빌드했다. `snapshot_ui`로 탭 상태를 읽고 `xcrun simctl io <UUID> screenshot <파일명>`으로 원본 화면을 저장했다.
