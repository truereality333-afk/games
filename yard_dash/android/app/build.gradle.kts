import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// ---------------------------------------------------------------------------
// Release signing. Credentials live in a key.properties file that is NEVER
// committed. Lookup order:
//   1. the path in env var YARD_DASH_KEY_PROPERTIES
//   2. android/key.properties (git-ignored)
// key.properties keys: storePassword, keyPassword, keyAlias, storeFile.
// Without it, release builds fall back to debug signing (not uploadable).
// ---------------------------------------------------------------------------
val keystoreProperties = Properties()
val keystorePropertiesFile: File = System.getenv("YARD_DASH_KEY_PROPERTIES")
    ?.let { file(it) }
    ?: rootProject.file("key.properties")
val hasReleaseKey = keystorePropertiesFile.exists()
if (hasReleaseKey) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

// ---------------------------------------------------------------------------
// AdMob App ID: single source of truth is lib/config.dart (AppConfig.admobAppId).
// ---------------------------------------------------------------------------
val admobAppId: String = run {
    val configText = rootProject.file("../lib/config.dart").readText()
    Regex("""admobAppId\s*=\s*'([^']+)'""").find(configText)?.groupValues?.get(1)
        ?: throw GradleException("Could not read AppConfig.admobAppId from lib/config.dart")
}

android {
    namespace = "com.truerealitygames.yarddash"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.truerealitygames.yarddash"
        // google_mobile_ads needs API 23+.
        minSdk = maxOf(flutter.minSdkVersion, 23)
        // Google Play requires a recent target API for new apps; 36 is the
        // highest installed/stable level.
        targetSdk = 36
        // Comes from pubspec.yaml "version: 1.0.0+1" -> versionName 1.0.0, versionCode 1.
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        manifestPlaceholders["admobAppId"] = admobAppId
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseKey) {
                signingConfigs.getByName("release")
            } else {
                logger.warn("key.properties not found: release build is DEBUG-signed and cannot be uploaded to Google Play.")
                signingConfigs.getByName("debug")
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
