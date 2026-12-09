# Tuist Previews

PR에서는 시뮬레이터용 Debug 빌드를, 로컬 수동 공유에서는 등록된 iPhone용 Debug 빌드를 기존 Tuist 프로젝트에 게시한다. [`gaeng2y/mulimi`](https://tuist.dev/gaeng2y/mulimi)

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

수동 공유 링크는 프로파일에 등록된 iPhone에서 열어 설치한다. 개발 서명 빌드를 실행하려면 기기에서 개발자 모드를 활성화한다. PR의 시뮬레이터 Preview는 Mac에서 아래 명령으로 실행한다.

```sh
mise exec -- tuist run <preview-url>

# 해당 브랜치에 업로드된 Preview가 있을 때
mise exec -- tuist run Mulimi@develop
```

Tuist macOS 앱의 Preview 페이지에서도 실행할 수 있다. `Mulimi@latest`는 **Tuist 프로젝트의 기본 브랜치**를 따른다. GitHub 연동은 저장소 기본 브랜치를 동기화할 수 있으므로 `develop` 빌드는 `@develop` 또는 개별 URL로 선택한다. 접근자는 프로젝트 조회 권한과 호환되는 시뮬레이터가 필요하다. [실행 방법](https://tuist.dev/en/docs/guides/features/previews)

## GitHub 연결과 CI

### 최초 연결

Tuist 계정 설정의 **Integrations**에서 Tuist GitHub App 설치 상태를 확인하고 `gaeng2y/Mulimi` 접근을 허용한다. 이어서 기존 `gaeng2y/mulimi` 프로젝트를 해당 저장소와 연결한다. 이 연결은 OIDC 인증과 자동 PR 코멘트의 선행 조건이다. [GitHub 연결 절차](https://tuist.dev/en/docs/guides/integrations/gitforge/github)

### 실행 조건

`.github/workflows/tuist-preview.yml`은 다음 이벤트를 처리한다.

- 같은 저장소에서 `develop`으로 보내는 PR: PR의 head 커밋을 빌드한다.
- Actions의 **Tuist Preview → Run workflow**: 선택한 브랜치를 빌드한다. workflow가 기본 브랜치에 등록돼야 수동 실행 메뉴가 나타난다.
- fork PR: 업로드 job을 건너뛴다.

기본 브랜치에 반영되기 전에도 PR 실행으로 workflow가 등록되면 CLI로 수동 실행할 수 있다. 이 저장소의 workflow ID는 `387766351`이다. workflow를 다시 만들었다면 `gh workflow list --all`에서 ID를 확인한다. `<작업 브랜치>`는 workflow 파일이 있는 브랜치로 바꾼다.

```sh
gh workflow run 387766351 --repo gaeng2y/Mulimi --ref '<작업 브랜치>'
```

`macos-15`의 `latest-stable` Xcode를 선택하고, mise로 고정된 Tuist를 설치한다. `contents: read`, `id-token: write` 권한으로 `tuist auth login`을 실행해 OIDC로 인증한다. 사용자 토큰을 CI secret으로 복사할 필요가 없다. [CI 인증](https://tuist.dev/en/docs/guides/integrations/continuous-integration)

Actions는 `TUIST_MULIMI_CACHE_ENABLED=0`으로 시뮬레이터용 의존성을 소스에서 빌드한다. 로컬에서는 `make tuist-cache`로 이후 생성에 사용할 외부 모듈 바이너리를 준비할 수 있다.

`tuist project show`는 사용자 세션을 조회하므로 로컬 공유의 사전 확인에만 사용한다. CI에서는 workflow의 OIDC 로그인 후 Preview 업로드 API가 CI 주체의 권한을 검사한다. Tuist 4.205.0의 [프로젝트 조회](https://github.com/tuist/tuist/blob/4.205.0/server/lib/tuist_web/controllers/api/projects_controller.ex)와 [Preview API](https://github.com/tuist/tuist/blob/4.205.0/server/lib/tuist_web/controllers/api/previews_controller.ex)는 인증 주체를 다르게 처리한다.

공유 성공 시 Actions summary에서 URL·빌드한 커밋·버전·실행 명령을 확인한다. Tuist GitHub 연동은 해당 PR에도 Preview 링크를 게시한다. 수동 실행은 Actions summary에서 결과를 확인한다. 업로드나 빌드가 실패하면 job이 실패하며 성공 링크를 만들지 않는다. 같은 PR의 새 실행은 이전 실행을 취소한다.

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
| PR에 코멘트가 없음 | Actions summary의 업로드 결과, Tuist GitHub App 설치·저장소 연결을 확인한다. |
| Watch 아이콘 또는 플랫폼 오류 | 전역 `-sdk iphonesimulator` 없이 지정된 Preview 명령을 사용한다. |
| 빌드 번호·리소스 검사 실패 | 같은 실행의 산출물과 Icon Composer 검증 로그를 확인한다. 실패한 산출물은 공유하지 않는다. |
| 링크 실행 실패 | Tuist 조회 권한과 iOS 26+ 시뮬레이터 설치 상태, 빌드 아키텍처를 확인한다. |
| `Simulator.app` 없음 / Code 260 | 선택한 Xcode의 Simulator GUI 설치를 확인한다. 다운로드·설치가 끝났다면 `simctl launch`로 앱 동작을 별도로 확인할 수 있지만, `tuist run` 전체 성공으로 기록하지 않는다. |

PR에는 로컬 검사, 실제 공유·실행, Actions 결과를 각각 기록한다. 실기기용 배포는 서명·프로비저닝과 설치 검증을 포함해 별도로 진행한다.
