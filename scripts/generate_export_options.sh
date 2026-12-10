#!/bin/bash
#
# Writes the ExportOptions.plist that `flutter build ipa --export-options-plist` uses
# to sign the archive with a manual (fastlane match) profile.
#
# Usage: scripts/generate_export_options.sh --method <m> --team-id <id> --bundle-id <id> --profile <name>
#        [--notification-bundle-id <id> --notification-profile <name>] [--output <path>]

set -euo pipefail

METHOD=""
TEAM_ID=""
BUNDLE_ID=""
PROFILE=""
NOTIFICATION_BUNDLE_ID=""
NOTIFICATION_PROFILE=""
OUTPUT="ExportOptions.plist"

while [[ $# -gt 0 ]]; do
    case $1 in
        --method)                 METHOD="$2"; shift 2 ;;
        --team-id)                TEAM_ID="$2"; shift 2 ;;
        --bundle-id)              BUNDLE_ID="$2"; shift 2 ;;
        --profile)                PROFILE="$2"; shift 2 ;;
        --notification-bundle-id) NOTIFICATION_BUNDLE_ID="$2"; shift 2 ;;
        --notification-profile)   NOTIFICATION_PROFILE="$2"; shift 2 ;;
        --output)                 OUTPUT="$2"; shift 2 ;;
        *) echo "Unknown option: $1" >&2; exit 1 ;;
    esac
done

if [[ -z "$METHOD" || -z "$TEAM_ID" || -z "$BUNDLE_ID" || -z "$PROFILE" ]]; then
    echo "Usage: $0 --method <app-store|release-testing|enterprise|development> --team-id <id> --bundle-id <id> --profile <name>" >&2
    exit 1
fi
if [[ ! "$METHOD" =~ ^(app-store|release-testing|enterprise|development)$ ]]; then
    echo "Invalid method: $METHOD" >&2
    exit 1
fi

PROFILES="        <key>${BUNDLE_ID}</key>
        <string>${PROFILE}</string>"
if [[ -n "$NOTIFICATION_BUNDLE_ID" && -n "$NOTIFICATION_PROFILE" ]]; then
    PROFILES="${PROFILES}
        <key>${NOTIFICATION_BUNDLE_ID}</key>
        <string>${NOTIFICATION_PROFILE}</string>"
fi

cat > "$OUTPUT" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>${METHOD}</string>
    <key>teamID</key>
    <string>${TEAM_ID}</string>
    <key>provisioningProfiles</key>
    <dict>
${PROFILES}
    </dict>
    <key>signingCertificate</key>
    <string>Apple Distribution</string>
    <key>signingStyle</key>
    <string>manual</string>
</dict>
</plist>
PLIST

echo "[export_options] $OUTPUT: method=$METHOD team=$TEAM_ID $BUNDLE_ID -> $PROFILE${NOTIFICATION_PROFILE:+, $NOTIFICATION_BUNDLE_ID -> $NOTIFICATION_PROFILE}"
