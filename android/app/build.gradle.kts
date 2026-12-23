import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The release key comes from android/key.properties on a release machine, or from CI secrets
// (ANDROID_KEYSTORE_PATH and friends). Neither is ever committed.
val keyProperties =
    Properties().apply {
        val file = rootProject.file("key.properties")
        if (file.exists()) file.inputStream().use { load(it) }
    }

// A blank value counts as missing: CI expands an unset secret to an empty string.
fun signingValue(property: String, environment: String): String? =
    (keyProperties.getProperty(property) ?: System.getenv(environment))?.takeIf { it.isNotBlank() }

val releaseStoreFile = signingValue("storeFile", "ANDROID_KEYSTORE_PATH")
val releaseStorePassword = signingValue("storePassword", "ANDROID_KEYSTORE_PASSWORD")
val releaseKeyAlias = signingValue("keyAlias", "ANDROID_KEY_ALIAS")
val releaseKeyPassword = signingValue("keyPassword", "ANDROID_KEY_PASSWORD")
val hasReleaseKey =
    listOf(releaseStoreFile, releaseStorePassword, releaseKeyAlias, releaseKeyPassword).all { it != null }

// google-services.json is not committed (README, Firebase): it sits in android/app. A build without it
// still runs, with no push; a release bundle for the store refuses.
val hasFirebaseConfig = file("google-services.json").exists()
if (hasFirebaseConfig) apply(plugin = "com.google.gms.google-services")

android {
    namespace = "com.bravynix.schoolerp"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.bravynix.schoolerp"
        minSdk = maxOf(flutter.minSdkVersion, 24)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                storeFile = file(releaseStoreFile!!)
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    buildTypes {
        release {
            // Without the release key, a release APK falls back to the debug key so
            // `flutter run --release` works on a developer's phone. A release bundle refuses
            // (below): a store build signed with the debug key could never be updated.
            signingConfig = signingConfigs.getByName(if (hasReleaseKey) "release" else "debug")
        }
    }
}

// Checked once the task graph is known and before any task runs, so no debug-signed store bundle is
// ever written: a check in the tasks themselves ran after the bundle was packaged and signed.
gradle.taskGraph.whenReady {
    val buildsStoreBundle = allTasks.any { it.project == project && it.name == "bundleRelease" }
    if (buildsStoreBundle && !hasFirebaseConfig) {
        throw GradleException(
            "A release bundle needs the Firebase file: google-services.json in android/app (README, Firebase).",
        )
    }
    if (buildsStoreBundle && !hasReleaseKey) {
        throw GradleException(
            "A release bundle needs the release key: storeFile, storePassword, keyAlias and keyPassword " +
                "in android/key.properties, or ANDROID_KEYSTORE_PATH, ANDROID_KEYSTORE_PASSWORD, " +
                "ANDROID_KEY_ALIAS and ANDROID_KEY_PASSWORD in CI.",
        )
    }
    // A release APK still builds without the key, for testing on a phone. It has the real app id, so say what that
    // costs. `quiet`, not `warn`: `flutter build` runs Gradle with -q, which hides warnings.
    val buildsReleaseApk = allTasks.any { it.project == project && it.name == "packageRelease" }
    if (buildsReleaseApk && !hasReleaseKey) {
        logger.quiet(
            "WARNING: this release APK is signed with the debug key, not the release key. A properly signed " +
                "version cannot be installed over it: the phone must uninstall it first.",
        )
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
