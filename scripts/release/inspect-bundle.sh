#!/bin/sh
# Submit the App Store export. Tuist 4.206.0's --json only analyzes locally.
set -eu
ipa=${1:?Pass the exported App Store IPA}
tag=${CI_TAG:?Set CI_TAG to the checked-out release tag}
case "$ipa" in
    *.ipa) ;;
    *) echo "Expected an exported .ipa file." >&2; exit 1 ;;
esac
printf '%s\n' "$tag" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$'
commit=$(git rev-parse HEAD)
if [ "$(git rev-parse "refs/tags/$tag^{commit}")" != "$commit" ]; then
    echo "Check out the release tag before submitting its IPA." >&2
    exit 1
fi

plist=$(mktemp)
trap 'rm -f "$plist"' EXIT
unzip -p "$ipa" Payload/Mulimi.app/Info.plist > "$plist"
if [ "$(plutil -extract CFBundleIdentifier raw "$plist")" != gaeng2y.DrinkWater ] ||
   [ "$(plutil -extract CFBundleShortVersionString raw "$plist")" != "$tag" ] ||
   [ "$(plutil -extract DTPlatformName raw "$plist")" != iphoneos ]; then
    echo "Expected Mulimi's iPhoneOS IPA for tag $tag." >&2
    exit 1
fi
build=$(plutil -extract CFBundleVersion raw "$plist")
echo "Tuist bundle analysis: $tag ($build), $commit, App Store IPA"
tuist inspect bundle "$ipa"
