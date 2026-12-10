/**
 * App build numbers and version names stored on the Jenkins controller as
 * global environment variables (Manage Jenkins → System → Global properties).
 * Shared by every agent. Reading and writing them needs these signatures approved
 * in Manage Jenkins → In-process Script Approval:
 *   staticMethod jenkins.model.Jenkins getInstance
 *   method hudson.model.Node getGlobalNodeProperties (and the follow-up prompts the first run raises)
 *
 * Build number key: APP_BN_<APP>_<ENV>_<PLATFORM>  e.g. APP_BN_MY_APP_DEV_IOS
 * Version name key: APP_VN_<APP>_<ENV>_<PLATFORM>  e.g. APP_VN_MY_APP_DEV_IOS
 *
 *   def appBuildNumbers = evaluate(readTrusted('jenkins/build_number.groovy'))
 *   def n = appBuildNumbers.next('my_app', 'dev', 'ios')  // last + 1, does not save
 *   appBuildNumbers.save('my_app', 'dev', 'ios', n)       // persist after successful build
 *   def v = appBuildNumbers.peekVersion('my_app', 'dev', 'ios')  // last stored, never incremented
 *   appBuildNumbers.saveVersion('my_app', 'dev', 'ios', v)
 */

def envKey(String appId, String envName, String platform) {
    return "APP_BN_${appId}_${envName}_${platform}".replaceAll('[^A-Za-z0-9_]', '_').toUpperCase()
}

def versionKey(String appId, String envName, String platform) {
    return "APP_VN_${appId}_${envName}_${platform}".replaceAll('[^A-Za-z0-9_]', '_').toUpperCase()
}

def envVarsMap() {
    def instance = jenkins.model.Jenkins.getInstance()
    def list = instance.getGlobalNodeProperties().getAll(hudson.slaves.EnvironmentVariablesNodeProperty)
    if (list == null || list.isEmpty()) {
        def prop = new hudson.slaves.EnvironmentVariablesNodeProperty()
        instance.getGlobalNodeProperties().add(prop)
        return prop.getEnvVars()
    }
    return list.get(0).getEnvVars()
}

def peek(String appId, String envName, String platform) {
    def raw = envVarsMap().get(envKey(appId, envName, platform))
    if (raw == null || raw.toString().trim().isEmpty()) {
        return 0
    }
    try {
        return Integer.parseInt(raw.toString().trim())
    } catch (Exception e) {
        return 0
    }
}

def next(String appId, String envName, String platform) {
    return String.valueOf(peek(appId, envName, platform) + 1)
}

def save(String appId, String envName, String platform, def value) {
    envVarsMap().put(envKey(appId, envName, platform), value.toString())
    jenkins.model.Jenkins.getInstance().save()
}

def peekVersion(String appId, String envName, String platform) {
    def raw = envVarsMap().get(versionKey(appId, envName, platform))
    if (raw == null) {
        return ''
    }
    return raw.toString().trim()
}

def saveVersion(String appId, String envName, String platform, def value) {
    def trimmed = value == null ? '' : value.toString().trim()
    if (trimmed.isEmpty()) {
        return
    }
    envVarsMap().put(versionKey(appId, envName, platform), trimmed)
    jenkins.model.Jenkins.getInstance().save()
}

/** X.Y.Z from the `version:` line of pubspec.yaml, or '' when there is none. */
@NonCPS
def versionFromPubspec(String pubspecText) {
    def matcher = pubspecText =~ /(?m)^version:\s*(\d+\.\d+\.\d+)/
    return matcher.find() ? matcher.group(1) : ''
}

return this
