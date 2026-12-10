#!/bin/bash
#
# Release build of the app for one flavor. Used by Jenkinsfile.android / Jenkinsfile.ios
# and runnable by hand with the same arguments.
#
# Output: release/<flavor>/<version>/<app_name>_<version>_<build_number>.{apk,aab,ipa}
# plus release/<flavor>/<version>/.build_number (read by the distribution scripts).

set -eo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
print_error()   { echo -e "${RED}[ERROR]${NC} $1"; }

show_usage() {
    cat <<USAGE
Usage: $0 <platform> <flavor> <build_number> <version_name> --app-name <name> [options]

  platform      android | ios
  flavor        dev | stg | prod
  build_number  positive integer
  version_name  X.Y.Z

Options:
  --app-name <name>                Prefix of the artifact file name (required)
  --env-file <path>                dart-define file (default: .env.<flavor>)
  --artifact <apk|aab|both>        Android artifact (default: aab)
  --team-id <id>                   Apple team ID (ios)
  --export-method <method>         app-store | release-testing | enterprise | development (ios)
  --bundle-id <id>                 Bundle ID of the Runner target (ios)
  --main-profile <name>            Provisioning profile of the Runner target (ios)
  --notification-bundle-id <id>    Bundle ID of the notification extension (ios, optional)
  --notification-profile <name>    Provisioning profile of the notification extension (ios, optional)

Without the ios signing options the IPA is built with whatever signing the
Xcode project has (Automatic for local runs).

Examples:
  $0 android dev 12 1.0.0 --app-name my_app --artifact both
  $0 ios prod 12 1.0.0 --app-name my_app --team-id ABCDE12345 --export-method app-store \\
     --bundle-id com.example.app --main-profile my_app_prod_app_store
USAGE
}

if [[ "$1" == "--help" || "$1" == "-h" ]]; then
    show_usage
    exit 0
fi
if [[ $# -lt 4 ]]; then
    print_error "Insufficient arguments provided"
    show_usage
    exit 1
fi

PLATFORM=$1
FLAVOR=$2
BUILD_NUMBER=$3
VERSION_NAME=$4
shift 4

APP_NAME=""
ENV_FILE=""
ARTIFACT="aab"
TEAM_ID=""
EXPORT_METHOD=""
BUNDLE_ID=""
MAIN_PROFILE=""
NOTIFICATION_BUNDLE_ID=""
NOTIFICATION_PROFILE=""

while [[ $# -gt 0 ]]; do
    case $1 in
        --app-name)               APP_NAME="$2"; shift 2 ;;
        --env-file)               ENV_FILE="$2"; shift 2 ;;
        --artifact)               ARTIFACT="$2"; shift 2 ;;
        --team-id)                TEAM_ID="$2"; shift 2 ;;
        --export-method)          EXPORT_METHOD="$2"; shift 2 ;;
        --bundle-id)              BUNDLE_ID="$2"; shift 2 ;;
        --main-profile)           MAIN_PROFILE="$2"; shift 2 ;;
        --notification-bundle-id) NOTIFICATION_BUNDLE_ID="$2"; shift 2 ;;
        --notification-profile)   NOTIFICATION_PROFILE="$2"; shift 2 ;;
        *)
            print_error "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
done

if [[ ! "$PLATFORM" =~ ^(android|ios)$ ]]; then
    print_error "Invalid platform: $PLATFORM. Must be 'android' or 'ios'"
    exit 1
fi
if [[ ! "$FLAVOR" =~ ^(dev|stg|prod)$ ]]; then
    print_error "Invalid flavor: $FLAVOR. Must be 'dev', 'stg', or 'prod'"
    exit 1
fi
if [[ ! "$BUILD_NUMBER" =~ ^[0-9]+$ ]]; then
    print_error "Invalid build number: $BUILD_NUMBER. Must be a positive integer"
    exit 1
fi
if [[ ! "$VERSION_NAME" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    print_error "Invalid version name: $VERSION_NAME. Must be in format X.Y.Z"
    exit 1
fi
if [[ ! "$ARTIFACT" =~ ^(apk|aab|both)$ ]]; then
    print_error "Invalid artifact: $ARTIFACT. Must be 'apk', 'aab', or 'both'"
    exit 1
fi
if [[ -z "$APP_NAME" ]]; then
    print_error "--app-name is required"
    exit 1
fi

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_ROOT"
source scripts/tool_path.sh
ENV_FILE="${ENV_FILE:-.env.$FLAVOR}"
RELEASE_DIR="$REPO_ROOT/release/$FLAVOR/$VERSION_NAME"
OUTPUT_BASENAME="${APP_NAME}_${VERSION_NAME}_${BUILD_NUMBER}"
VERSION_DATE="$(date '+%Y-%m-%d-%H:%M')"

if [[ -f .fvmrc ]] && command -v fvm >/dev/null 2>&1; then
    FLUTTER=(fvm flutter)
else
    FLUTTER=(flutter)
fi

# Catches an env file pasted into the wrong Jenkins credential before a 20-minute build.
check_env_file() {
    if [[ ! -f "$ENV_FILE" ]]; then
        print_error "Environment file not found: $ENV_FILE (copy .env.example)"
        exit 1
    fi
    local app_env
    app_env="$(sed -n 's/^APP_ENV=//p' "$ENV_FILE" | tr -d '[:space:]"')"
    if [[ "$app_env" != "$FLAVOR" ]]; then
        print_error "$ENV_FILE has APP_ENV='$app_env', expected '$FLAVOR'"
        exit 1
    fi
    if ! grep -q '^API_BASE_URL=..*' "$ENV_FILE"; then
        print_error "$ENV_FILE has no API_BASE_URL"
        exit 1
    fi
}

check_env_file
mkdir -p "$RELEASE_DIR"

FLUTTER_BUILD_ARGS=(
    --release
    --flavor "$FLAVOR"
    --build-name "$VERSION_NAME"
    --build-number "$BUILD_NUMBER"
    --dart-define-from-file="$ENV_FILE"
    --dart-define=APP_VERSION="$VERSION_NAME"
    --dart-define=BUILD_NUMBER="$BUILD_NUMBER"
    --dart-define=VERSION_DATE="$VERSION_DATE"
)

build_apk() {
    local output="build/app/outputs/flutter-apk/app-$FLAVOR-release.apk"
    print_info "Building APK..."
    rm -f "$output"
    "${FLUTTER[@]}" build apk "${FLUTTER_BUILD_ARGS[@]}"
    cp "$output" "$RELEASE_DIR/$OUTPUT_BASENAME.apk"
    print_success "APK copied to: $RELEASE_DIR/$OUTPUT_BASENAME.apk"
}

build_aab() {
    local output="build/app/outputs/bundle/${FLAVOR}Release/app-$FLAVOR-release.aab"
    print_info "Building AAB..."
    rm -f "$output"
    "${FLUTTER[@]}" build appbundle "${FLUTTER_BUILD_ARGS[@]}"
    cp "$output" "$RELEASE_DIR/$OUTPUT_BASENAME.aab"
    print_success "AAB copied to: $RELEASE_DIR/$OUTPUT_BASENAME.aab"
}

build_android() {
    if [[ ! -f "android/key.$FLAVOR.properties" ]]; then
        print_warning "android/key.$FLAVOR.properties not found: signing with the debug key"
    fi
    case $ARTIFACT in
        apk)  build_apk ;;
        aab)  build_aab ;;
        both) build_apk; build_aab ;;
    esac
}

# The project uses Swift Package Manager; CocoaPods only runs once a plugin brings a Podfile back.
install_ios_pods() {
    [[ -f ios/Podfile ]] || return 0
    export LANG="${LANG:-en_US.UTF-8}"
    rm -rf ios/Pods ios/.symlinks
    "${FLUTTER[@]}" precache --ios

    # CocoaPods' CDN downloads stall on HTTP/2 from some networks.
    local curl_home="${TMPDIR:-/tmp}/cocoapods-curl-home"
    mkdir -p "$curl_home"
    printf -- '--http1.1\n' > "$curl_home/.curlrc"
    export CURL_HOME="$curl_home"

    local attempt
    for attempt in 1 2 3; do
        if (cd ios && pod install --repo-update); then
            return
        fi
        print_warning "pod install attempt $attempt/3 failed; retrying in $((attempt * 15))s"
        sleep $((attempt * 15))
    done
    print_error "pod install failed after 3 attempts"
    exit 1
}

# Read by ios/Flutter/Release-<flavor>.xcconfig through `#include?`, so these values
# apply to the Runner target only and win over ios/Flutter/flavors/<flavor>.xcconfig.
write_ci_signing_xcconfig() {
    cat > ios/Flutter/ci-signing.xcconfig <<XCCONFIG
PRODUCT_BUNDLE_IDENTIFIER = $BUNDLE_ID
DEVELOPMENT_TEAM = $TEAM_ID
CODE_SIGN_STYLE = Manual
CODE_SIGN_IDENTITY = Apple Distribution
PROVISIONING_PROFILE_SPECIFIER = $MAIN_PROFILE
XCCONFIG
    if [[ -n "$NOTIFICATION_PROFILE" ]]; then
        cat > ios/Flutter/ci-signing-notification.xcconfig <<XCCONFIG
PRODUCT_BUNDLE_IDENTIFIER = $NOTIFICATION_BUNDLE_ID
DEVELOPMENT_TEAM = $TEAM_ID
CODE_SIGN_STYLE = Manual
CODE_SIGN_IDENTITY = Apple Distribution
PROVISIONING_PROFILE_SPECIFIER = $NOTIFICATION_PROFILE
XCCONFIG
    fi
}

build_ios() {
    local ipa_args=()
    rm -f ios/Flutter/ci-signing.xcconfig ios/Flutter/ci-signing-notification.xcconfig
    if [[ -n "$MAIN_PROFILE" ]]; then
        if [[ -z "$TEAM_ID" || -z "$EXPORT_METHOD" || -z "$BUNDLE_ID" ]]; then
            print_error "--main-profile also needs --team-id, --export-method and --bundle-id"
            exit 1
        fi
        if [[ -n "$NOTIFICATION_PROFILE" && -z "$NOTIFICATION_BUNDLE_ID" ]]; then
            print_error "--notification-profile also needs --notification-bundle-id"
            exit 1
        fi
        write_ci_signing_xcconfig
        local export_args=(--method "$EXPORT_METHOD" --team-id "$TEAM_ID" --bundle-id "$BUNDLE_ID" --profile "$MAIN_PROFILE")
        if [[ -n "$NOTIFICATION_PROFILE" ]]; then
            export_args+=(--notification-bundle-id "$NOTIFICATION_BUNDLE_ID" --notification-profile "$NOTIFICATION_PROFILE")
        fi
        bash scripts/generate_export_options.sh "${export_args[@]}" --output "$REPO_ROOT/ExportOptions.plist"
        ipa_args+=(--export-options-plist="$REPO_ROOT/ExportOptions.plist")
    fi

    rm -rf build/ios/ipa
    "${FLUTTER[@]}" pub get
    install_ios_pods

    print_info "Building IPA..."
    "${FLUTTER[@]}" build ipa "${FLUTTER_BUILD_ARGS[@]}" "${ipa_args[@]}"

    local ipa_file
    ipa_file=$(find build/ios/ipa -name "*.ipa" -type f 2>/dev/null | head -1)
    if [[ -z "$ipa_file" ]]; then
        print_error "No IPA found under build/ios/ipa"
        exit 1
    fi
    cp "$ipa_file" "$RELEASE_DIR/$OUTPUT_BASENAME.ipa"
    print_success "IPA copied to: $RELEASE_DIR/$OUTPUT_BASENAME.ipa"
}

print_info "App: $APP_NAME | Platform: $PLATFORM | Flavor: $FLAVOR | Version: $VERSION_NAME ($BUILD_NUMBER)"
print_info "Flutter: ${FLUTTER[*]} ($("${FLUTTER[@]}" --version 2>/dev/null | head -1))"

case $PLATFORM in
    android) build_android ;;
    ios)     build_ios ;;
esac

echo "$BUILD_NUMBER" > "$RELEASE_DIR/.build_number"
print_success "Build completed: release/$FLAVOR/$VERSION_NAME/"
