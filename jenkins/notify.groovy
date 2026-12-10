/**
 * Google Chat notification for a finished build, shared by both Jenkinsfiles.
 *
 *   def notify = evaluate(readTrusted('jenkins/notify.groovy'))
 *   notify.send(this, CFG, 'ios', 'FAILED', 'Jenkins build failed.', notify.captureFailureLog(this))
 *
 * Skipped when cfg.googleChatCredentialId is empty. A notification failure never
 * fails the build.
 */

/**
 * Writes the last [lines] console lines to a file for the failure message and
 * returns its path, or '' when the log cannot be read.
 * Needs `method org.jenkinsci.plugins.workflow.support.steps.build.RunWrapper getRawBuild`
 * and `method hudson.model.Run getLog int` approved in In-process Script Approval;
 * until then the message is sent without the log.
 */
def captureFailureLog(script, int lines = 50) {
    try {
        def tail = stripConsoleNotes(script.currentBuild.rawBuild.getLog(lines))
        def path = '.jenkins_failure_log.txt'
        script.writeFile file: path, text: tail
        return path
    } catch (Exception e) {
        script.echo "[notify] Could not capture the last ${lines} log lines: ${e.message}"
        return ''
    }
}

@NonCPS
def stripConsoleNotes(List<String> lines) {
    return lines.collect { it.replaceAll(/\u001B\[[0-9;]*m/, '').replaceAll(/\[8mha:\S*\[0m/, '').trim() }.join('\n')
}

def send(script, Map cfg, String platform, String status, String message, String failureLogPath = '') {
    if (!cfg?.googleChatCredentialId) {
        script.echo '[notify] googleChatCredentialId is empty in jenkins/app.groovy; skipping notification'
        return
    }
    def env = script.env
    def params = script.params
    def version = env.RESOLVED_VERSION_NAME?.trim() ?: params.VERSION_NAME?.trim() ?: 'N/A'
    def buildNum = env.RESOLVED_BUILD_NUMBER?.trim() ?: params.BUILD_NUMBER_PARAM?.trim() ?: 'N/A'
    def branch = (env.BRANCH_NAME ?: 'N/A').toString().replaceAll(/^origin\//, '')
    def consoleUrl = (env.BUILD_URL ?: '') + 'console'
    try {
        script.withCredentials([script.string(credentialsId: cfg.googleChatCredentialId, variable: 'GOOGLE_CHAT_WEBHOOK_URL')]) {
            script.withEnv([
                "NOTIFY_APP=${cfg.appId}",
                "NOTIFY_ENV=${cfg.envName}",
                "NOTIFY_VERSION=${version}",
                "NOTIFY_BUILD=${buildNum}",
                "NOTIFY_PLATFORM=${platform}",
                "NOTIFY_STATUS=${status}",
                "NOTIFY_MESSAGE=${message}",
                "NOTIFY_CONSOLE_URL=${consoleUrl}",
                "NOTIFY_BRANCH=${branch}",
                "NOTIFY_FAILURE_LOG=${failureLogPath}",
            ]) {
                script.sh '''
                    set +x
                    . scripts/google_chat_notification.sh
                    send_google_chat_notification "$NOTIFY_APP" "$NOTIFY_ENV" "$NOTIFY_VERSION" "$NOTIFY_BUILD" \
                        "$NOTIFY_PLATFORM" "$NOTIFY_STATUS" "$NOTIFY_MESSAGE" "$NOTIFY_CONSOLE_URL" \
                        "$NOTIFY_BRANCH" "$NOTIFY_FAILURE_LOG"
                '''
            }
        }
    } catch (Exception e) {
        script.echo "[notify] Google Chat notification skipped: ${e.message}"
    }
}

return this
