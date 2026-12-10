#!/bin/bash
#
# Fetches packages and regenerates code (Riverpod, freezed, json_serializable),
# so a build never depends on generated files someone forgot to commit.

set -euo pipefail

cd "$(dirname "$0")/.."
source scripts/tool_path.sh
if [[ -f .fvmrc ]] && command -v fvm >/dev/null 2>&1; then
    FLUTTER=(fvm flutter)
    DART=(fvm dart)
else
    FLUTTER=(flutter)
    DART=(dart)
fi

"${FLUTTER[@]}" pub get
"${DART[@]}" run build_runner build --delete-conflicting-outputs
