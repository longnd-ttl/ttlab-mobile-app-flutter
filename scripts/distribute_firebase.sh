#!/bin/bash
#
# Uploads a built artifact from release/<env>/<version>/ to Firebase App Distribution
# (APK for android, IPA for ios).
#
# Usage: scripts/distribute_firebase.sh <ios|android> <env> <version> <build_number> \
#          --app-name <name> --firebase-app-id <id> --groups <g1,g2> [--branch <name>]
#
# GOOGLE_APPLICATION_CREDENTIALS must point at a service account JSON with the
# "Firebase App Distribution Admin" role on the Firebase project.

set -euo pipefail

if [[ $# -lt 4 ]]; then
    echo "Usage: $0 <ios|android> <env> <version> <build_number> --app-name <name> --firebase-app-id <id> --groups <groups> [--branch <name>]" >&2
    exit 1
fi

PLATFORM="$1"
ENV_NAME="$2"
VERSION_NAME="$3"
BUILD_NUMBER="$4"
shift 4
APP_NAME=""
FIREBASE_APP_ID=""
TESTER_GROUPS=""
BRANCH="N/A"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --app-name)        APP_NAME="$2"; shift 2 ;;
        --firebase-app-id) FIREBASE_APP_ID="$2"; shift 2 ;;
        --groups)          TESTER_GROUPS="$2"; shift 2 ;;
        --branch)          BRANCH="$2"; shift 2 ;;
        *) echo "Unknown option: $1" >&2; exit 1 ;;
    esac
done

[[ -n "$APP_NAME" && -n "$FIREBASE_APP_ID" && -n "$TESTER_GROUPS" ]] \
    || { echo "--app-name, --firebase-app-id and --groups are required" >&2; exit 1; }
[[ -f "${GOOGLE_APPLICATION_CREDENTIALS:-}" ]] \
    || { echo "GOOGLE_APPLICATION_CREDENTIALS does not point at a file" >&2; exit 1; }

case "$PLATFORM" in
    ios)     EXT=ipa ;;
    android) EXT=apk ;;
    *) echo "Invalid platform: $PLATFORM" >&2; exit 1 ;;
esac

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$REPO_ROOT/scripts/tool_path.sh"
ARTIFACT="$REPO_ROOT/release/$ENV_NAME/$VERSION_NAME/${APP_NAME}_${VERSION_NAME}_${BUILD_NUMBER}.$EXT"
[[ -f "$ARTIFACT" ]] || { echo "Artifact not found: $ARTIFACT" >&2; exit 1; }

if ! command -v firebase >/dev/null 2>&1; then
    for p in "$HOME/.nvm/versions/node/current/bin" "$HOME/.local/bin" /opt/homebrew/bin /usr/local/bin; do
        if [[ -x "$p/firebase" ]]; then export PATH="$p:$PATH"; break; fi
    done
fi
command -v firebase >/dev/null 2>&1 || { echo "Firebase CLI not found: npm install -g firebase-tools" >&2; exit 1; }

RELEASE_NOTES="App: $APP_NAME
Environment: $ENV_NAME
Version: $VERSION_NAME ($BUILD_NUMBER)
Branch: $BRANCH
Build date: $(date '+%Y-%m-%d %H:%M')"

echo "[firebase] Distributing $ARTIFACT to $TESTER_GROUPS"
firebase appdistribution:distribute "$ARTIFACT" \
    --app "$FIREBASE_APP_ID" \
    --groups "$TESTER_GROUPS" \
    --release-notes "$RELEASE_NOTES"
