/**
 * Jenkins agent node names offered in the AGENT parameter (Jenkins also uses each
 * node name as a label). The first one is the default. iOS jobs need a Mac agent
 * with Xcode, CocoaPods, fastlane and the AWS profile from jenkins/app.groovy.
 *
 * Declarative `agent` / `parameters` blocks cannot call methods, so resolve
 * the values into plain variables at the top of the Jenkinsfile:
 *
 *   def agents = evaluate(readTrusted('jenkins/agents.groovy'))
 *   def AGENT_CHOICES = agents.list().join('\n')
 *   def DEFAULT_AGENT = agents.defaultAgent()
 */

def list() {
    return [
        'built-in',
    ]
}

def defaultAgent() {
    return list().first()
}

return this
