#!/bin/bash

input=$(cat)
file=$(printf '%s' "$input" | grep -o '"file_path"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed 's/.*"file_path"[[:space:]]*:[[:space:]]*"//; s/"$//')

[[ "$file" == *.dart ]] || exit 0
[[ -f "$file" ]] || exit 0
command -v dart >/dev/null 2>&1 || exit 0

dart format "$file" >/dev/null 2>&1

if output=$(dart analyze "$file" 2>&1); then
  exit 0
fi

echo "dart analyze error in $file:" >&2
echo "$output" >&2
exit 2
