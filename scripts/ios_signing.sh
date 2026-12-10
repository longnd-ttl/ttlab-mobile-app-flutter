#!/bin/bash
#
# iOS code signing for Jenkins agents launched over SSH.
#
# A Jenkins agent started over SSH has no GUI login session, so the login keychain
# stays locked and codesign cannot reach its private keys. This script puts the
# certificates from S3 (fastlane match, read-only) into a dedicated keychain owned
# by the agent user, keeps it unlocked for the build, and proves that this user
# can actually sign before the (long) build starts.
#
# Usage: scripts/ios_signing.sh sync | unlock | cleanup
#
#   sync     create keychain, download from S3, verify (run before the build)
#   unlock   unlock the keychain again (run in the same sh step as the build)
#   cleanup  delete the keychain and its password file (run in post/cleanup)
#
# Env for sync:
#   SIGNING_TEAM_ID, SIGNING_MATCH_TYPE (appstore|adhoc),
#   SIGNING_MAIN_BUNDLE_ID, SIGNING_MAIN_PROFILE,
#   SIGNING_NOTIFICATION_BUNDLE_ID, SIGNING_NOTIFICATION_PROFILE (optional),
#   MATCH_PASSWORD, MATCH_S3_BUCKET, MATCH_S3_REGION,
#   AWS_PROFILE  named profile in ~/.aws of the agent user with read access to MATCH_S3_BUCKET
# Optional:
#   SIGNING_KEYCHAIN_ID  keychain name suffix (default: JOB_BASE_NAME, else "local")
#   SIGNING_STATE_DIR    where the keychain password is kept (default: <repo>/.jenkins/signing)

set -euo pipefail

TAG="[ios_signing]"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
source "$SCRIPT_DIR/tool_path.sh"

KEYCHAIN_ID="$(printf '%s' "${SIGNING_KEYCHAIN_ID:-${JOB_BASE_NAME:-local}}" | tr -c 'A-Za-z0-9_.-' '_')"
KEYCHAIN_NAME="ci-signing-${KEYCHAIN_ID}.keychain-db"
KEYCHAIN_PATH="$HOME/Library/Keychains/$KEYCHAIN_NAME"
STATE_DIR="${SIGNING_STATE_DIR:-$REPO_ROOT/.jenkins/signing}"
PASSWORD_FILE="$STATE_DIR/keychain-password"
PROFILE_DIRS=(
    "$HOME/Library/MobileDevice/Provisioning Profiles"
    "$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles"
)
EXPIRY_WARNING_DAYS=30

log()  { echo "$TAG $*"; }
warn() { echo "$TAG WARNING: $*"; }
die()  { echo "$TAG ERROR: $*" >&2; exit 1; }

require_env() {
    local name
    for name in "$@"; do
        [[ -n "${!name:-}" ]] || die "$name is not set"
    done
}

# --- keychain search list -------------------------------------------------------

# Prints the user keychain search list, one path per line, dropping entries whose
# file no longer exists (left behind by aborted builds).
current_search_list() {
    local line
    while IFS= read -r line; do
        line="${line#"${line%%[![:space:]]*}"}"
        line="${line#\"}"
        line="${line%\"}"
        [[ -n "$line" && -e "$line" ]] && printf '%s\n' "$line"
    done < <(security list-keychains -d user)
}

add_to_search_list() {
    local others=() line
    while IFS= read -r line; do
        [[ "$line" == "$KEYCHAIN_PATH" ]] || others+=("$line")
    done < <(current_search_list)
    # First in the list: codesign and fastlane's WWDR check look there first.
    security list-keychains -d user -s "$KEYCHAIN_PATH" ${others[@]+"${others[@]}"}
}

delete_keychain() {
    if [[ -e "$KEYCHAIN_PATH" ]]; then
        security delete-keychain "$KEYCHAIN_PATH" 2>/dev/null || rm -f "$KEYCHAIN_PATH"
    fi
}

create_keychain() {
    mkdir -p "$STATE_DIR"
    chmod 700 "$STATE_DIR"
    local password
    password="$(openssl rand -hex 24)"
    (umask 077 && printf '%s' "$password" > "$PASSWORD_FILE")

    delete_keychain
    security create-keychain -p "$password" "$KEYCHAIN_PATH"
    # No -t / -l: never auto-lock, also not on sleep.
    security set-keychain-settings "$KEYCHAIN_PATH"
    security unlock-keychain -p "$password" "$KEYCHAIN_PATH"
    add_to_search_list
    log "Created keychain $KEYCHAIN_PATH"
}

keychain_password() {
    [[ -f "$PASSWORD_FILE" ]] || die "Keychain password file not found ($PASSWORD_FILE). Run '$0 sync' first in this workspace."
    cat "$PASSWORD_FILE"
}

# Intermediate certs codesign needs to build the chain. Imported into our own
# keychain so no sudo / System keychain access is needed on the agent.
install_wwdr_intermediates() {
    local tmp name
    tmp="$(mktemp -d)"
    for name in AppleWWDRCAG3 AppleWWDRCAG4; do
        if curl -fsSL --retry 3 -o "$tmp/$name.cer" "https://www.apple.com/certificateauthority/$name.cer"; then
            security import "$tmp/$name.cer" -k "$KEYCHAIN_PATH" >/dev/null 2>&1 || true
        else
            warn "Could not download $name.cer; codesign may fail if it is not installed elsewhere"
        fi
    done
    rm -rf "$tmp"
}

# --- fastlane match ---------------------------------------------------------------

load_s3_credentials() {
    require_env AWS_PROFILE
    # Access keys in the environment take precedence over AWS_PROFILE in the AWS SDK.
    unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
    if command -v aws >/dev/null 2>&1; then
        aws configure list-profiles 2>/dev/null | grep -qx "$AWS_PROFILE" \
            || die "AWS profile '$AWS_PROFILE' is not configured for $(whoami) on this agent (~/.aws/credentials or ~/.aws/config)"
    fi
    export AWS_PROFILE
    export AWS_REGION="${AWS_REGION:-$MATCH_S3_REGION}"
    log "Using AWS profile $AWS_PROFILE"
}

run_match() {
    local fastlane_dir="$REPO_ROOT/scripts/fastlane"
    export SIGNING_KEYCHAIN_NAME="$KEYCHAIN_NAME"
    SIGNING_KEYCHAIN_PASSWORD="$(keychain_password)"
    export SIGNING_KEYCHAIN_PASSWORD
    export FASTLANE_SKIP_UPDATE_CHECK=1 FASTLANE_HIDE_CHANGELOG=1 CI=true

    log "Downloading signing files from s3://$MATCH_S3_BUCKET/${MATCH_S3_OBJECT_PREFIX:-match/} (read-only)"
    if command -v bundle >/dev/null 2>&1 && (cd "$fastlane_dir" && bundle check >/dev/null 2>&1); then
        (cd "$fastlane_dir" && bundle exec fastlane ios sync_signing)
    else
        command -v fastlane >/dev/null 2>&1 || die "fastlane not found. Install with: brew install fastlane (or bundle install in $fastlane_dir)"
        (cd "$fastlane_dir" && fastlane ios sync_signing)
    fi
    unset SIGNING_KEYCHAIN_PASSWORD

    # match already does this when given keychain_password; repeating it is harmless and
    # guarantees codesign never shows an "allow access" prompt nobody can click over SSH.
    security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$(keychain_password)" "$KEYCHAIN_PATH" >/dev/null
}

# --- verification -----------------------------------------------------------------

# SHA-1 of every valid codesigning identity for the team in our keychain.
team_identity_hashes() {
    security find-identity -v -p codesigning "$KEYCHAIN_PATH" \
        | awk -v team="($SIGNING_TEAM_ID)" 'index($0, team) { print $2 }'
}

verify_agent_user() {
    local user ssh_session="no"
    user="$(id -un)"
    [[ -n "${SSH_CONNECTION:-}" ]] && ssh_session="yes"
    log "Agent user: $user | HOME: $HOME | SSH session: $ssh_session"
    [[ -O "$HOME" ]] || die "HOME ($HOME) is not owned by $user. The Jenkins SSH user must have its own home directory."
    [[ -O "$KEYCHAIN_PATH" ]] || die "Keychain $KEYCHAIN_PATH is not owned by $user"
}

# Signs a throwaway binary exactly like Xcode will: same user, same session, no GUI.
verify_codesign() {
    local hashes hash tmp
    hashes="$(team_identity_hashes)"
    [[ -n "$hashes" ]] || die "No valid codesigning identity for team $SIGNING_TEAM_ID in $KEYCHAIN_PATH. \
Is the certificate in S3 expired or revoked? An admin must run 'fastlane ios renew_signing' from scripts/fastlane."

    tmp="$(mktemp -d)"
    cp /usr/bin/true "$tmp/probe"
    for hash in $hashes; do
        if codesign --force --timestamp=none --keychain "$KEYCHAIN_PATH" --sign "$hash" "$tmp/probe" 2>"$tmp/err"; then
            log "codesign test OK with identity $hash"
            rm -rf "$tmp"
            return 0
        fi
    done
    cat "$tmp/err" >&2
    rm -rf "$tmp"
    die "codesign test failed for $(id -un). errSecInternalComponent = keychain locked or partition list missing; \
'unable to build chain' = WWDR intermediate missing."
}

profile_value() {
    plutil -extract "$2" raw -o - "$1" 2>/dev/null || true
}

# Finds the newest installed profile with this Name, validates it and makes sure
# it exists in both the legacy and the Xcode 16+ profile directories.
verify_profile() {
    local bundle_id="$1" profile_name="$2"
    local tmp best="" best_expiry=0 dir file expiry_iso expiry
    tmp="$(mktemp -d)"

    for dir in "${PROFILE_DIRS[@]}"; do
        [[ -d "$dir" ]] || continue
        for file in "$dir"/*.mobileprovision; do
            [[ -f "$file" ]] || continue
            security cms -D -i "$file" > "$tmp/candidate.plist" 2>/dev/null || continue
            [[ "$(profile_value "$tmp/candidate.plist" Name)" == "$profile_name" ]] || continue
            expiry_iso="$(profile_value "$tmp/candidate.plist" ExpirationDate)"
            expiry="$(date -j -u -f '%Y-%m-%dT%H:%M:%SZ' "$expiry_iso" +%s 2>/dev/null || echo 0)"
            if (( expiry > best_expiry )); then
                best="$file"
                best_expiry="$expiry"
                cp "$tmp/candidate.plist" "$tmp/best.plist"
            fi
        done
    done

    [[ -n "$best" ]] || die "Profile '$profile_name' ($bundle_id) is not installed for $(id -un)"
    [[ -r "$best" ]] || die "Profile $best is not readable by $(id -un)"

    local now days_left team app_id uuid
    now="$(date -u +%s)"
    days_left=$(( (best_expiry - now) / 86400 ))
    (( best_expiry > now )) || die "Profile '$profile_name' expired. An admin must run 'fastlane ios renew_signing' from scripts/fastlane."
    (( days_left >= EXPIRY_WARNING_DAYS )) || warn "Profile '$profile_name' expires in $days_left days - renew it soon"

    team="$(profile_value "$tmp/best.plist" TeamIdentifier.0)"
    [[ "$team" == "$SIGNING_TEAM_ID" ]] || die "Profile '$profile_name' belongs to team $team, expected $SIGNING_TEAM_ID"
    app_id="$(profile_value "$tmp/best.plist" Entitlements.application-identifier)"
    [[ "$app_id" == "$SIGNING_TEAM_ID.$bundle_id" ]] || die "Profile '$profile_name' is for $app_id, expected $SIGNING_TEAM_ID.$bundle_id"

    local identities i cert_hash matched=""
    identities="$(team_identity_hashes)"
    for (( i = 0; ; i++ )); do
        cert_hash="$(plutil -extract "DeveloperCertificates.$i" raw -o - "$tmp/best.plist" 2>/dev/null \
            | base64 -D 2>/dev/null \
            | openssl x509 -inform DER -noout -fingerprint -sha1 2>/dev/null \
            | sed -e 's/.*=//' -e 's/://g')" || true
        [[ -n "$cert_hash" ]] || break
        if grep -qi "^$cert_hash\$" <<< "$identities"; then
            matched="$cert_hash"
            break
        fi
    done
    [[ -n "$matched" ]] || die "Profile '$profile_name' was not created with any certificate in the keychain. Renew the profile."
    uuid="$(profile_value "$tmp/best.plist" UUID)"
    for dir in "${PROFILE_DIRS[@]}"; do
        mkdir -p "$dir"
        [[ -f "$dir/$uuid.mobileprovision" ]] || cp "$best" "$dir/$uuid.mobileprovision"
    done
    rm -rf "$tmp"
    log "Profile OK: '$profile_name' ($bundle_id), expires in $days_left days, cert $matched"
}

# --- commands ---------------------------------------------------------------------

cmd_sync() {
    require_env SIGNING_TEAM_ID SIGNING_MATCH_TYPE SIGNING_MAIN_BUNDLE_ID SIGNING_MAIN_PROFILE \
        MATCH_PASSWORD MATCH_S3_BUCKET MATCH_S3_REGION
    load_s3_credentials
    create_keychain
    install_wwdr_intermediates
    run_match
    verify_agent_user
    verify_codesign
    verify_profile "$SIGNING_MAIN_BUNDLE_ID" "$SIGNING_MAIN_PROFILE"
    if [[ -n "${SIGNING_NOTIFICATION_BUNDLE_ID:-}" ]]; then
        require_env SIGNING_NOTIFICATION_PROFILE
        verify_profile "$SIGNING_NOTIFICATION_BUNDLE_ID" "$SIGNING_NOTIFICATION_PROFILE"
    fi
    log "Signing ready for team $SIGNING_TEAM_ID ($SIGNING_MATCH_TYPE)"
}

cmd_unlock() {
    [[ -e "$KEYCHAIN_PATH" ]] || die "Keychain $KEYCHAIN_PATH not found. Run '$0 sync' first."
    security unlock-keychain -p "$(keychain_password)" "$KEYCHAIN_PATH"
    # Another job's cleanup on this agent may have rewritten the search list.
    add_to_search_list
    log "Keychain unlocked: $KEYCHAIN_PATH"
}

cmd_cleanup() {
    delete_keychain
    rm -rf "$STATE_DIR"
    log "Removed keychain $KEYCHAIN_PATH"
}

case "${1:-}" in
    sync)    cmd_sync ;;
    unlock)  cmd_unlock ;;
    cleanup) cmd_cleanup ;;
    *)
        echo "Usage: $0 sync | unlock | cleanup" >&2
        exit 1
        ;;
esac
