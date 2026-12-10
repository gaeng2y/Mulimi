# Tuist Previews

Preview는 요청 시 수동으로 공유하고, main 릴리스 태그에서는 실기기용 Release 빌드를 자동 공유한다. 로컬에서는 등록된 iPhone용 Debug 빌드를, GitHub Actions에서는 선택한 브랜치의 시뮬레이터용 Debug 빌드를 게시한다. [`gaeng2y/mulimi`](https://tuist.dev/gaeng2y/mulimi)

## 설정과 준비

- `.mise.toml`이 Tuist **4.206.0**을 고정한다. `mise install` 후 `mise exec -- tuist version`으로 확인한다.
- 루트 `Tuist.swift`가 `fullHandle`과 Generated Project 구성을 선언한다. `Tuist/Tuist.swift`는 이 버전의 설정 탐색 위치에 포함되지 않는다.
- iOS/watchOS 26 이상 SDK가 포함된 Xcode가 필요하다. 실행할 Mac에는 iOS 26 이상 시뮬레이터 런타임도 설치한다.
- `tuist run`으로 Simulator 창까지 열려면 선택한 Xcode에 `Simulator.app` GUI가 있어야 한다.
- Builds, Xcode Cache, 원격 Module Cache를 기본으로 사용한다. 인증 없는 빌드는 `TUIST_MULIMI_CLOUD_ENABLED=0 make preview-build`로 실행한다. [공통 설정](tuist-builds-and-cache.md)을 따른다.
- 공유할 때는 Tuist 계정에 해당 프로젝트의 업로드·조회 권한이 있어야 한다.

```sh
mise install
mise exec -- tuist auth login
mise exec -- tuist project show gaeng2y/mulimi
```

설정 위치는 Tuist 4.206.0의 [설정 로더](https://github.com/tuist/tuist/blob/4.206.0/cli/Sources/TuistConfigLoader/SwiftConfigLoader.swift)를 기준으로 한다. 로그인 세션과 CI 인증은 [공식 CI 안내](https://tuist.dev/en/docs/guides/integrations/continuous-integration)를 따른다.

## 로컬 빌드와 공유

```sh
# 시뮬레이터용 빌드·검증
make preview-build

# 실기기용 빌드·서명 검증만 실행
make preview-build PREVIEW_PLATFORM=device

# 실기기용 빌드·서명 검증 후 공유
make preview-share
```

실기기용 빌드에는 Xcode에 서명 가능한 개발자 계정과 인증서가 필요하다. 수신할 iPhone은 앱과 위젯의 프로비저닝 프로파일에 포함돼야 한다. Watch 앱을 설치할 때는 해당 Watch도 등록한다. [Tuist 실기기 공유 안내](https://tuist.dev/en/docs/guides/features/previews/xcode)

1. `XCConfig/Secrets.xcconfig`가 없으면 템플릿과 `TEAM_ID`로 준비한다. 기본 팀 ID는 기존 CI와 같다.
2. Tuist/Xcode/SDK 버전을 출력하고 의존성을 설치한다.
3. `tuist generate --no-open --configuration Debug`로 프로젝트를 생성한다. 로컬 기본값은 `make tuist-setup`과 `only-external` 프로필을 통한 캐시 재사용이다. GitHub Actions에서는 소스로 빌드한다.
4. 기존 Icon Composer 보정·검증 스크립트를 실행한다.
5. `tuist xcodebuild build`로 `Mulimi` 스킴을 Debug로 빌드하고 `Build.xcresult`를 남긴다. 대상은 시뮬레이터용 `generic/platform=iOS Simulator` 또는 실기기용 `generic/platform=iOS`다. Watch SDK는 Xcode가 선택한다.
6. 앱·위젯·워치의 bundle ID, 실행 파일, 대상 플랫폼과 버전, 앱 에셋과 UI·현지화 프레임워크를 검사한다. 실기기용은 각 번들의 직접 설치용 프로파일과 앱 전체의 코드 서명까지 확인한다.
7. 공유 명령은 해당 실행의 DerivedData 경로와 `Debug`/iOS를 지정해 `tuist share --json`을 실행한다.

산출물은 Git에서 제외된 `.build/tuist-preview/run-*/`에 보관한다. 실행마다 새 DerivedData를 만들어 이전 앱을 업로드하지 않도록 한다. `build.json`에는 빌드 시작 시점의 커밋·미커밋 변경 여부·버전·앱 경로가 있고, 공유 성공 시 `preview.json`에 URL을 기록한다. 로그에 출력된 해당 실행 경로를 사용한다. 누적된 산출물은 필요할 때 `.build/tuist-preview/`에서 정리한다.

시뮬레이터용은 코드 서명을 끈다. 모든 Preview는 PostHog 설정을 비워 기존 NoOp 분석 경로로 동작한다.

### 빌드 번호

- CI: `GITHUB_RUN_NUMBER.GITHUB_RUN_ATTEMPT` — 재실행도 다른 번호를 사용한다.
- 로컬 빌드 번호는 UTC 시각 `YYYYMMDDHHMMSS`다.
- 재현용 번호가 필요하면 `PREVIEW_BUILD_NUMBER=123.2 make preview-build`처럼 지정한다. 공유 시에는 아직 업로드하지 않은 값을 사용한다.
- `APP_BUILD_NUMBER`를 xcodebuild 인자로 전달하므로 앱·위젯·워치에 함께 적용된다. 릴리스 버전 SSOT는 `Tuist/ProjectDescriptionHelpers/AppVersion.swift`다.

Tuist는 같은 빌드·버전의 중복 업로드를 거부할 수 있으므로 CI에서 고유한 번호를 사용한다. [Previews 공식 안내](https://tuist.dev/en/docs/guides/features/previews)

## Preview 실행

실기기용 공유 링크는 프로파일에 등록된 iPhone에서 열어 설치한다. 개발 서명 빌드를 실행하려면 기기에서 개발자 모드를 활성화한다. 시뮬레이터용 Preview는 Mac에서 아래 명령으로 실행한다.

```sh
mise exec -- tuist run <preview-url>

# 해당 브랜치에 업로드된 Preview가 있을 때
mise exec -- tuist run Mulimi@develop
```

Tuist macOS 앱의 Preview 페이지에서도 실행할 수 있다. `Mulimi@latest`는 **Tuist 프로젝트의 기본 브랜치**를 따른다. GitHub 연동은 저장소 기본 브랜치를 동기화할 수 있으므로 `develop` 빌드는 `@develop` 또는 개별 URL로 선택한다. 접근자는 프로젝트 조회 권한과 호환되는 시뮬레이터가 필요하다. [실행 방법](https://tuist.dev/en/docs/guides/features/previews)

## GitHub 연결과 CI

### 최초 연결

Tuist 계정 설정의 **Integrations**에서 Tuist GitHub App 설치 상태를 확인하고 `gaeng2y/Mulimi` 접근을 허용한다. Actions에서 OIDC로 인증하려면 기존 `gaeng2y/mulimi` 프로젝트를 해당 저장소와 연결한다. [GitHub 연결 절차](https://tuist.dev/en/docs/guides/integrations/gitforge/github)

### 실행 조건

Actions의 **Tuist Preview → Run workflow**에서 브랜치를 선택하거나 아래 명령으로 실행한다. 수동 실행 메뉴는 워크플로가 기본 브랜치에 등록되면 표시된다.

```sh
gh workflow run 387766351 --repo gaeng2y/Mulimi --ref '<작업 브랜치>'
```

`macos-15`의 `latest-stable` Xcode를 선택하고, mise로 고정된 Tuist를 설치한다. `contents: read`, `id-token: write` 권한으로 `tuist auth login`을 실행해 OIDC로 인증한다. 사용자 토큰을 CI secret으로 복사할 필요가 없다. [CI 인증](https://tuist.dev/en/docs/guides/integrations/continuous-integration)

Actions는 `TUIST_MULIMI_CACHE_ENABLED=0`으로 시뮬레이터용 의존성을 소스에서 빌드한다. 로컬에서는 `make tuist-cache`로 이후 생성에 사용할 외부 모듈 바이너리를 준비할 수 있다.

`tuist project show`는 사용자 세션을 조회하므로 로컬 공유의 사전 확인에만 사용한다. CI에서는 workflow의 OIDC 로그인 후 Preview 업로드 API가 CI 주체의 권한을 검사한다. Tuist 4.205.0의 [프로젝트 조회](https://github.com/tuist/tuist/blob/4.205.0/server/lib/tuist_web/controllers/api/projects_controller.ex)와 [Preview API](https://github.com/tuist/tuist/blob/4.205.0/server/lib/tuist_web/controllers/api/previews_controller.ex)는 인증 주체를 다르게 처리한다.

공유 성공 시 Actions summary에서 URL·빌드한 커밋·버전·실행 명령을 확인한다. 같은 브랜치에서 다시 수동 실행하면 진행 중인 이전 실행을 취소한다.

## 검증과 문제 해결

```sh
make lint
make arch-check
make preview-check
make preview-build
```

`make preview-check`는 오래된 산출물, 플랫폼·버전 불일치, 리소스 누락, 직접 설치용 프로파일과 업로드 실패 처리를 검사한다. 실제 설치 검증은 `make preview-share`가 출력한 URL을 등록된 iPhone에서 열어 진행한다.

| 증상 | 확인할 항목 |
| --- | --- |
| 로그인 갱신 시간 초과 | `tuist auth login`으로 재인증하고 서버 접근을 확인한다. 인증 없는 빌드는 `TUIST_MULIMI_CLOUD_ENABLED=0 make preview-build`로 진행할 수 있다. |
| OIDC 인증 실패 | Tuist의 GitHub 저장소 연결과 job의 `id-token: write` 권한을 확인한다. |
| Watch 아이콘 또는 플랫폼 오류 | 전역 `-sdk iphonesimulator` 없이 지정된 Preview 명령을 사용한다. |
| 빌드 번호·리소스 검사 실패 | 같은 실행의 산출물과 Icon Composer 검증 로그를 확인한다. 실패한 산출물은 공유하지 않는다. |
| 링크 실행 실패 | Tuist 조회 권한과 iOS 26+ 시뮬레이터 설치 상태, 빌드 아키텍처를 확인한다. |
| `Simulator.app` 없음 / Code 260 | 선택한 Xcode의 Simulator GUI 설치를 확인한다. 다운로드·설치가 끝났다면 `simctl launch`로 앱 동작을 별도로 확인할 수 있지만, `tuist run` 전체 성공으로 기록하지 않는다. |

PR에는 로컬 검사, 실제 공유·실행, Actions 결과를 각각 기록한다. 실기기용 배포는 서명·프로비저닝과 설치 검증을 포함해 별도로 진행한다.

## 릴리스 태그에서 실기기 Preview 공유

`2.8.0`은 Xcode Cloud의 **Release Distribution / Archive - iOS**로 성공한 태그다. [해당 커밋의 검사](https://github.com/gaeng2y/Mulimi/commit/186e0aa/checks)에서 확인할 수 있다. App Store Connect에서 이 워크플로의 태그 시작 조건이 실제 버전 태그(예: `2.8.0`)와 일치하는지 확인한다.

- Cloud의 archive 후처리는 성공한 `Release Distribution` 태그 실행에서 태그·체크아웃 커밋 일치와 `main` 포함 여부를 검사한다. App Store Connect에서 등록 기기용 Ad Hoc 배포 산출물을 제공하도록 설정하고, 프로젝트 Preview 업로드 권한이 있는 `TUIST_TOKEN`을 비밀 변수로 둔다.
- `CI_AD_HOC_SIGNED_APP_PATH`의 IPA에서 앱·위젯·Watch 서명, 직접 설치 프로파일, 버전과 리소스를 검사하고 그 파일을 공유한다. Cloud 로그에 태그·커밋·버전·빌드 번호와 설치 링크가 남는다. 등록된 iPhone에서 설치·실행한 버전을 릴리스 기록과 대조한다.
- 실패하면 Cloud 로그의 경고를 확인하고 해당 빌드의 **동일한 Ad Hoc IPA**를 내려받는다. 아래 명령은 빌드나 TestFlight 배포를 시작하지 않는다. 같은 바이너리 ID와 빌드 번호를 다시 올리면 Tuist가 중복 업로드를 거부한다. 이 경우 대시보드의 기존 링크와 기기 설치를 확인한다. 새 빌드 번호로 재배포하지 않는다.

```sh
git switch --detach 2.8.0
CI_TAG=2.8.0 mise exec -- scripts/release/share-preview.sh /path/to/Mulimi.ipa
```

[Apple의 Xcode Cloud 변수 안내](https://developer.apple.com/documentation/xcode/environment-variable-reference)
