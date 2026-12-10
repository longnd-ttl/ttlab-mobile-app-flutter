/**
 * Checks out the job's branch and returns its name.
 *
 * Jobs use skipDefaultCheckout() and a selectable agent, so Jenkins does not
 * set GIT_BRANCH by itself. Call from the Checkout stage:
 *
 *   def gitCheckout = evaluate(readTrusted('jenkins/checkout.groovy'))
 *   env.BRANCH_NAME = gitCheckout.run(this, cfg.seedRepoPath)
 *
 * seedRepoPath (optional): a clone of this repository on the agent. A fresh
 * workspace is first copied from it, which is much faster than a full clone
 * over a slow link. Empty = clone normally.
 */

def normalizeBranch(String raw) {
    if (raw == null) {
        return ''
    }
    def branch = raw.trim()
    if (!branch || branch == 'HEAD' || branch == '*' || branch == '**') {
        return ''
    }
    branch = branch.replaceFirst(/^refs\/heads\//, '')
    branch = branch.replaceFirst(/^remotes\/origin\//, '')
    branch = branch.replaceFirst(/^origin\//, '')
    branch = branch.replaceFirst(/^\*\//, '')
    return branch.trim()
}

def currentBranch(script) {
    def raw = (script.env.GIT_LOCAL_BRANCH ?: script.env.GIT_BRANCH ?: script.env.BRANCH_NAME ?: '').toString().trim()
    def branch = normalizeBranch(raw)
    if (!branch && script.scm?.branches) {
        branch = normalizeBranch((script.scm.branches[0]?.name ?: '').toString())
    }
    return branch ?: ''
}

def branchFromGit(script) {
    def fromGit = script.sh(
        script: '''
            set +e
            branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null | tr -d "[:space:]")
            if [ -n "$branch" ] && [ "$branch" != "HEAD" ]; then
                echo "$branch"
                exit 0
            fi
            git branch -r --points-at HEAD 2>/dev/null \
                | sed -e "s/^[* ]*//" -e "s|^origin/||" \
                | grep -v "HEAD" \
                | head -1
        ''',
        returnStdout: true
    ).trim()
    return normalizeBranch(fromGit)
}

def seedWorkspace(script, String seedRepoPath) {
    if (!seedRepoPath) {
        return
    }
    script.withEnv(["SEED_REPO=${seedRepoPath}"]) {
        script.sh '''
            set -e
            if [ -d .git ]; then
                echo "[Checkout] Workspace already has .git; skipping seed copy"
            elif [ ! -d "$SEED_REPO/.git" ]; then
                echo "[Checkout] No clone at $SEED_REPO; cloning normally"
            else
                rsync -a --exclude='ios/Pods/' --exclude='ios/.symlinks/' --exclude='ios/Flutter/Generated.xcconfig' \
                    --exclude='ios/Flutter/ephemeral/' --exclude='build/' --exclude='.dart_tool/' --exclude='release/' \
                    "$SEED_REPO/" "$WORKSPACE/"
                echo "[Checkout] Seeded workspace from $SEED_REPO"
            fi
        '''
    }
}

def checkoutScm(script) {
    def gitVars = null
    script.retry(5) {
        // HTTP/2 resets on large shallow fetches from some networks; HTTP/1.1 is stable.
        script.withEnv([
            'GIT_HTTP_LOW_SPEED_LIMIT=0',
            'GIT_HTTP_LOW_SPEED_TIME=999999',
            'GIT_CONFIG_COUNT=1',
            'GIT_CONFIG_KEY_0=http.version',
            'GIT_CONFIG_VALUE_0=HTTP/1.1',
        ]) {
            gitVars = script.checkout([$class: 'GitSCM',
                branches: script.scm.branches,
                extensions: [
                    [$class: 'CloneOption', shallow: true, depth: 1, noTags: true, reference: '', timeout: 90],
                    [$class: 'LocalBranch', localBranch: '**'],
                ],
                submodules: [],
                userRemoteConfigs: script.scm.userRemoteConfigs
            ])
        }
    }
    return gitVars
}

def run(script, String seedRepoPath = '') {
    seedWorkspace(script, seedRepoPath)
    def gitVars = checkoutScm(script)
    if (gitVars?.GIT_COMMIT) {
        script.env.GIT_COMMIT = gitVars.GIT_COMMIT.toString()
    }
    if (gitVars?.GIT_BRANCH) {
        script.env.GIT_BRANCH = gitVars.GIT_BRANCH.toString()
    }
    if (gitVars?.GIT_LOCAL_BRANCH) {
        script.env.GIT_LOCAL_BRANCH = gitVars.GIT_LOCAL_BRANCH.toString()
    }
    def branch = currentBranch(script) ?: branchFromGit(script) ?: 'N/A'
    script.echo "[Checkout] Branch: ${branch}"
    return branch
}

return this
