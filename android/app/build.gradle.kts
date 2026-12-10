import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// App identity: keep in sync with ios/Flutter/flavors/app.xcconfig and the bundle IDs in
// jenkins/app.groovy.
val baseApplicationId = "com.example.app"
val baseAppName = "App"
val flavorApplicationIds = mapOf(
    "dev" to "$baseApplicationId.dev",
    "stg" to "$baseApplicationId.stg",
    "prod" to baseApplicationId,
)
val flavorAppNames = mapOf(
    "dev" to "$baseAppName Dev",
    "stg" to "$baseAppName Stg",
    "prod" to baseAppName,
)

// android/key.<flavor>.properties is written by Jenkins (or by hand on a release machine)
// and never committed. Without it the flavor falls back to the debug key, which Google
// Play rejects, so Jenkins requires it for prod.
fun keystoreProperties(flavor: String): Properties? {
    val file = rootProject.file("key.$flavor.properties")
    if (!file.exists()) return null
    return Properties().apply { file.inputStream().use { load(it) } }
}

android {
    namespace = "com.example.tllab.flutter"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    buildFeatures {
        resValues = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        flavorApplicationIds.keys.forEach { flavor ->
            val props = keystoreProperties(flavor) ?: return@forEach
            create(flavor) {
                storeFile = file(props.getProperty("storeFile"))
                storePassword = props.getProperty("storePassword")
                keyAlias = props.getProperty("keyAlias")
                keyPassword = props.getProperty("keyPassword")
            }
        }
    }

    flavorDimensions += "env"
    productFlavors {
        flavorApplicationIds.forEach { (flavor, id) ->
            create(flavor) {
                dimension = "env"
                applicationId = id
                resValue("string", "app_name", flavorAppNames.getValue(flavor))
                signingConfig = signingConfigs.findByName(flavor) ?: signingConfigs.getByName("debug")
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
