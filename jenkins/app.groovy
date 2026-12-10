/**
 * The single source of every value the Jenkins jobs need for this app.
 * A new project copied from this base fills in every CHANGE_ME here, and sets
 * the same app identity in ios/Flutter/flavors/app.xcconfig and
 * android/app/build.gradle.kts.
 *
 * Values still set to CHANGE_ME make the job stop in the "Validate config"
 * stage, but only when the stage that needs them would run (e.g. Firebase app
 * IDs are checked only when DISTRIBUTE includes firebase).
 *
 * Jenkins credentials, where <APP>_<ENV> is appId and the env upper-cased
 * (e.g. MY_APP_DEV), each bound only in the stage that uses it:
 *   ENV_<APP>_<ENV>                        Secret file  .env.<env> (APP_ENV, API_BASE_URL), every run
 *   MATCH_PASSWORD_<APP>_<ENV>             Secret text  fastlane match passphrase, every iOS run
 *   ANDROID_KEYSTORE_<APP>_<ENV>           Secret file  release .jks, when androidReleaseKeystore is true
 *   ANDROID_KEYSTORE_PASSWORD_<APP>_<ENV>  Username with password: key alias / store and key password
 *   FIREBASE_ACCOUNT_<APP>_<ENV>           Secret file  service account JSON, DISTRIBUTE firebase
 *   APP_STORE_CONNECT_P8_<APP>_<ENV>       Secret file  App Store Connect API key, iOS DISTRIBUTE store
 *   GOOGLE_PLAY_JSON_<APP>_<ENV>           Secret file  Play service account JSON, Android DISTRIBUTE store
 * plus gitSshCredentialId (prod tags) and googleChatCredentialId (optional) below.
 *
 *   def app = evaluate(readTrusted('jenkins/app.groovy'))
 *   def cfg = app.config('dev')
 */

def settings() {
    return [
        // Lowercase letters, digits and underscores (e.g. my_app). Prefix of build numbers
        // (APP_BN_<APP>_*), artifact names, credential IDs and iOS profile names.
        appId: 'CHANGE_ME',
        // Git tag on prod builds: <tagSlug>_<platform>_release_<version>. Empty = appId.
        tagSlug: '',
        // Remove an env from this list until it is ready; its jobs then refuse to run.
        environments: ['dev', 'stg', 'prod'],

        // Must match ios/Flutter/flavors/<env>.xcconfig and android/app/build.gradle.kts.
        bundleIds: [
            dev: 'CHANGE_ME',
            stg: 'CHANGE_ME',
            prod: 'CHANGE_ME',
        ],
        // Only when the Android applicationId differs from the iOS bundle ID.
        androidApplicationIds: [:],
        // true = the job signs with the ANDROID_KEYSTORE_* credentials and fails without them;
        // false = debug key (fine for Firebase testers, rejected by Google Play).
        androidReleaseKeystore: [dev: false, stg: false, prod: true],

        ios: [
            // dev/stg ship ad-hoc, prod ships to the App Store; prod is often the customer's team.
            teamIds: [dev: 'CHANGE_ME', stg: 'CHANGE_ME', prod: 'CHANGE_ME'],
            // Profile names: <profileBase>_<env>_ad_hoc (dev/stg), <profileBase>_prod_app_store. Empty = appId.
            profileBase: '',
            // true when the project has a notification service extension with bundle ID <bundleId>.notification.
            notificationExtension: false,
            // App Store Connect API key (role App Manager) used for TestFlight; the .p8 is a Jenkins credential.
            appStoreConnect: [
                dev: [keyId: 'CHANGE_ME', issuerId: 'CHANGE_ME'],
                stg: [keyId: 'CHANGE_ME', issuerId: 'CHANGE_ME'],
                prod: [keyId: 'CHANGE_ME', issuerId: 'CHANGE_ME'],
            ],
        ],

        // fastlane match storage. awsProfile is a named profile in ~/.aws on every Mac agent
        // with read access to the bucket.
        signingStorage: [
            dev: [bucket: 'CHANGE_ME', region: 'CHANGE_ME', awsProfile: 'CHANGE_ME'],
            stg: [bucket: 'CHANGE_ME', region: 'CHANGE_ME', awsProfile: 'CHANGE_ME'],
            prod: [bucket: 'CHANGE_ME', region: 'CHANGE_ME', awsProfile: 'CHANGE_ME'],
        ],

        // Firebase App Distribution: app IDs from the Firebase console (Project settings → Your apps).
        // Prod iOS is signed for the App Store, which App Distribution rejects, so it has no ID.
        firebase: [
            appIds: [
                dev: [android: 'CHANGE_ME', ios: 'CHANGE_ME'],
                stg: [android: 'CHANGE_ME', ios: 'CHANGE_ME'],
                prod: [android: 'CHANGE_ME', ios: ''],
            ],
            testerGroups: [android: 'android-testers', ios: 'ios-testers'],
        ],

        // Secret text credential holding a Google Chat webhook URL. Empty = no notification.
        googleChatCredentialId: '',
        // SSH username with private key credential allowed to push tags; used by prod builds only.
        gitSshCredentialId: 'CHANGE_ME',
        // Optional absolute path of a clone on the agent used to seed a fresh workspace; empty = plain clone.
        seedRepoPath: '',
    ]
}

def environments() {
    return settings().environments
}

def credentialSuffix(String appId, String envName) {
    return "${appId}_${envName}".toUpperCase().replaceAll('[^A-Z0-9_]', '_')
}

/** Flattened values for one environment, or null when envName is not enabled. */
def config(String envName) {
    def s = settings()
    if (!(envName in s.environments)) {
        return null
    }
    def isProd = envName == 'prod'
    def suffix = credentialSuffix(s.appId, envName)
    def bundleId = s.bundleIds[envName]
    def profileBase = "${s.ios.profileBase ?: s.appId}_${envName}"
    def profileKind = isProd ? 'app_store' : 'ad_hoc'
    def storage = s.signingStorage[envName]
    def asc = s.ios.appStoreConnect[envName]
    def firebaseIds = s.firebase.appIds[envName] ?: [:]

    return [
        appId: s.appId,
        envName: envName,
        isProd: isProd,
        tagSlug: s.tagSlug ?: s.appId,
        bundleId: bundleId,
        androidApplicationId: s.androidApplicationIds[envName] ?: bundleId,
        androidReleaseKeystore: s.androidReleaseKeystore[envName] == true,

        teamId: s.ios.teamIds[envName],
        matchType: isProd ? 'appstore' : 'adhoc',
        exportMethod: isProd ? 'app-store' : 'release-testing',
        mainProfile: "${profileBase}_${profileKind}",
        notificationBundleId: s.ios.notificationExtension ? "${bundleId}.notification" : '',
        notificationProfile: s.ios.notificationExtension ? "${profileBase}_notification_${profileKind}" : '',
        appStoreConnectKeyId: asc.keyId,
        appStoreConnectIssuerId: asc.issuerId,

        signingBucket: storage.bucket,
        signingRegion: storage.region,
        awsProfile: storage.awsProfile,

        firebaseAndroidAppId: firebaseIds.android ?: '',
        firebaseIosAppId: firebaseIds.ios ?: '',
        firebaseAndroidGroups: s.firebase.testerGroups.android,
        firebaseIosGroups: s.firebase.testerGroups.ios,

        googleChatCredentialId: s.googleChatCredentialId,
        gitSshCredentialId: s.gitSshCredentialId,
        seedRepoPath: s.seedRepoPath,

        envFileCredentialId: "ENV_${suffix}",
        matchPasswordCredentialId: "MATCH_PASSWORD_${suffix}",
        androidKeystoreCredentialId: "ANDROID_KEYSTORE_${suffix}",
        androidKeystorePasswordCredentialId: "ANDROID_KEYSTORE_PASSWORD_${suffix}",
        firebaseCredentialId: "FIREBASE_ACCOUNT_${suffix}",
        appStoreConnectCredentialId: "APP_STORE_CONNECT_P8_${suffix}",
        googlePlayCredentialId: "GOOGLE_PLAY_JSON_${suffix}",
    ]
}

/**
 * Names of the values a run needs but that are still CHANGE_ME or empty.
 * distribute: firebase | store | both | none.
 */
def missingValues(Map cfg, String platform, String distribute) {
    def required = [appId: cfg.appId]
    def toFirebase = distribute in ['firebase', 'both']
    def toStore = distribute in ['store', 'both']
    if (platform == 'ios') {
        required += [
            bundleId: cfg.bundleId,
            teamId: cfg.teamId,
            signingBucket: cfg.signingBucket,
            signingRegion: cfg.signingRegion,
            awsProfile: cfg.awsProfile,
        ]
        if (toStore) {
            required += [appStoreConnectKeyId: cfg.appStoreConnectKeyId, appStoreConnectIssuerId: cfg.appStoreConnectIssuerId]
        }
        if (toFirebase) {
            required += [firebaseIosAppId: cfg.firebaseIosAppId]
        }
    } else {
        if (toStore) {
            required += [androidApplicationId: cfg.androidApplicationId]
        }
        if (toFirebase) {
            required += [firebaseAndroidAppId: cfg.firebaseAndroidAppId]
        }
    }
    if (cfg.isProd) {
        required += [gitSshCredentialId: cfg.gitSshCredentialId]
    }
    return required.findAll { k, v -> !v || v.toString().contains('CHANGE_ME') }.keySet().toList()
}

return this
