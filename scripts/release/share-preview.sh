#!/bin/sh
set -eu
exec python3 scripts/tuist-preview.py share --platform device --ipa "$1" --release-tag "${CI_TAG:?Set CI_TAG to the checked-out release tag}"
