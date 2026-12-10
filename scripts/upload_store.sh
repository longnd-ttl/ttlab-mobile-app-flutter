#!/bin/bash
#
# Uploads a built artifact from release/<env>/<version>/ to TestFlight (ios) or
# Google Play (android, AAB as a draft on --track).
#
# Usage: scripts/upload_store.sh <ios|android> <env> <version> <build_number> --app-name <name> --app-id <bundle/package> [--track internal]
#
# Credentials come from the environment (set by the Jenkinsfiles):
#   ios:     APP_STORE_CONNECT_KEY_ID, APP_STORE_CONNECT_ISSUER_ID, APP_STORE_CONNECT_KEY_FILEPATH
#   android: GOOGLE_PLAY_JSON_KEY_FILE

set -euo pipefail

if [[ $# -lt 4 ]]; then
    echo "Usage: $0 <ios|android> <env> <version> <build_number> --app-name <name> --app-id <id> [--track internal]" >&2
    exit 1
fi

PLATFORM="$1"
ENV_NAME="$2"
VERSION_NAME="$3"
BUILD_NUMBER="$4"
shift 4
APP_NAME=""
APP_ID=""
TRACK="internal"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --app-name) APP_NAME="$2"; shift 2 ;;
        --app-id)   APP_ID="$2"; shift 2 ;;
        --track)    TRACK="$2"; shift 2 ;;
        *) echo "Unknown option: $1" >&2; exit 1 ;;
    esac
done

[[ -n "$APP_NAME" && -n "$APP_ID" ]] || { echo "--app-name and --app-id are required" >&2; exit 1; }

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$REPO_ROOT/scripts/tool_path.sh"
ARTIFACT_BASE="$REPO_ROOT/release/$ENV_NAME/$VERSION_NAME/${APP_NAME}_${VERSION_NAME}_${BUILD_NUMBER}"
FASTLANE_DIR="$REPO_ROOT/scripts/fastlane"
export FASTLANE_SKIP_UPDATE_CHECK=1 FASTLANE_HIDE_CHANGELOG=1 CI=true

run_fastlane() {
    if command -v bundle >/dev/null 2>&1 && (cd "$FASTLANE_DIR" && bundle check >/dev/null 2>&1); then
        (cd "$FASTLANE_DIR" && bundle exec fastlane "$@")
    else
        command -v fastlane >/dev/null 2>&1 || { echo "fastlane not found: brew install fastlane" >&2; exit 1; }
        (cd "$FASTLANE_DIR" && fastlane "$@")
    fi
}

case "$PLATFORM" in
    ios)
        export UPLOAD_IPA_PATH="$ARTIFACT_BASE.ipa"
        export APP_IDENTIFIER="$APP_ID"
        echo "[upload_store] TestFlight: $UPLOAD_IPA_PATH ($APP_ID)"
        run_fastlane ios upload_testflight
        ;;
    android)
        export UPLOAD_AAB_PATH="$ARTIFACT_BASE.aab"
        export PACKAGE_NAME="$APP_ID"
        export TRACK
        echo "[upload_store] Google Play ($TRACK): $UPLOAD_AAB_PATH ($APP_ID)"
        run_fastlane android upload_play
        ;;
    *)
        echo "Invalid platform: $PLATFORM" >&2
        exit 1
        ;;
esac
