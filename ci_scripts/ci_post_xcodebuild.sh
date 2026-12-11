#!/bin/sh
# Xcode Cloud exports its signed IPAs after a successful archive action.
set -eu

[ "${CI_WORKFLOW:-}" = "Release Distribution" ] || exit 0
[ "${CI_XCODEBUILD_ACTION:-}" = archive ] || exit 0
[ "${CI_XCODEBUILD_EXIT_CODE:-}" = 0 ] || exit 0
[ "${CI_GIT_REF:-}" = "refs/tags/${CI_TAG:-}" ] || exit 0
printf '%s\n' "${CI_TAG:-}" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' || exit 0

cd "${CI_PRIMARY_REPOSITORY_PATH:-$(dirname "$0")/..}"
# Cloud checkouts can be shallow. Prove ancestry before publishing either IPA.
if [ "$(git rev-parse --is-shallow-repository)" = true ]; then
    set -- --unshallow
else
    set --
fi
if ! git fetch "$@" --no-tags origin +refs/heads/main:refs/remotes/origin/main "refs/tags/$CI_TAG:refs/tags/$CI_TAG" ||
   [ "$(git rev-parse HEAD)" != "${CI_COMMIT:-}" ] ||
   [ "$(git rev-parse "refs/tags/$CI_TAG^{commit}")" != "$CI_COMMIT" ] ||
   ! git merge-base --is-ancestor HEAD refs/remotes/origin/main; then
    echo "warning: Skipping Tuist reports: could not verify release commit on main." >&2
    exit 0
fi

export PATH="$HOME/.local/bin:$PATH"
export TUIST_MULIMI_CLOUD_ENABLED=1
publish() {
    [ -f "$1" ] || return 0
    script=$1
    ipa=$2
    if [ -d "$ipa" ]; then
        set -- "$ipa"/*.ipa
        if [ "$#" -ne 1 ]; then
            echo "warning: $script expected one exported IPA in $ipa" >&2
            return 0
        fi
        ipa=$1
    fi
    if [ ! -f "$ipa" ]; then
        echo "warning: $script skipped: missing signed IPA ($ipa)." >&2
    elif [ -z "${TUIST_TOKEN:-}" ]; then
        echo "warning: $script skipped: configure TUIST_TOKEN in Xcode Cloud." >&2
    elif ! mise exec -- "$script" "$ipa"; then
        echo "warning: $script failed for $CI_TAG ($CI_COMMIT). Retry with the same exported IPA." >&2
    fi
}

echo "Tuist release reports: $CI_TAG ($CI_COMMIT)"
publish scripts/release/share-preview.sh "${CI_AD_HOC_SIGNED_APP_PATH:-}"
publish scripts/release/inspect-bundle.sh "${CI_APP_STORE_SIGNED_APP_PATH:-}"
