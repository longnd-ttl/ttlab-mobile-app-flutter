#!/bin/bash
#
# Posts a build result to Google Chat. Source this file, then call
#   send_google_chat_notification <app> <env> <version> <build> <platform> <status> <message> \
#       [build_console_url] [branch] [failure_log_path]
# The webhook URL comes only from GOOGLE_CHAT_WEBHOOK_URL; without it nothing is sent.
# Never add the env file or any credential to the message: the chat space is wider
# than the people allowed to read them.

send_google_chat_notification() {
    local app_name="$1" environment="$2" version="$3" build_number="$4" platform="$5"
    local status="$6" message="$7" build_console_url="${8:-}" branch="${9:-N/A}" failure_log_path="${10:-}"

    if [[ -z "${GOOGLE_CHAT_WEBHOOK_URL:-}" ]]; then
        echo "[google_chat] GOOGLE_CHAT_WEBHOOK_URL is not set; skipping notification"
        return 0
    fi

    local header="✅ *App build – Success*"
    [[ "$status" == "SUCCESS" ]] || header="❌ *App build – Failed*"

    local log_section=""
    if [[ "$status" != "SUCCESS" && -n "$failure_log_path" && -f "$failure_log_path" ]]; then
        log_section="

📋 *Last log lines:*
\`\`\`
$(cat "$failure_log_path")
\`\`\`"
    fi

    local console_section=""
    [[ -z "$build_console_url" ]] || console_section="

📎 *Full build log:* $build_console_url"

    local text="${header}

📱 *App:* $app_name
🌍 *Environment:* $environment
🔗 *Branch:* $branch
📦 *Version:* $version ($build_number)
📲 *Platform:* $platform
📝 *Message:* $message${log_section}${console_section}

⏰ *Time:* $(date '+%Y-%m-%d %H:%M:%S')"

    local payload
    payload=$(jq -n --arg text "$text" '{text: $text}')
    if curl -X POST "$GOOGLE_CHAT_WEBHOOK_URL" -H "Content-Type: application/json" -d "$payload" \
        --silent --show-error --fail --output /dev/null; then
        echo "[google_chat] Notification sent ($status)"
    else
        echo "[google_chat] Failed to send notification ($status)"
    fi
}
