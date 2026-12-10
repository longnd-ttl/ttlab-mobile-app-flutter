#!/bin/bash
#
# Sourced by the build scripts. Jenkins agents launched over SSH get a minimal PATH
# without Homebrew, fvm or the pub cache, so flutter, pod, fastlane and aws are not found.

for tool_dir in /opt/homebrew/bin /usr/local/bin "$HOME/fvm/default/bin" "$HOME/.pub-cache/bin"; do
    if [[ -d "$tool_dir" && ":$PATH:" != *":$tool_dir:"* ]]; then
        PATH="$tool_dir:$PATH"
    fi
done
unset tool_dir
export PATH
