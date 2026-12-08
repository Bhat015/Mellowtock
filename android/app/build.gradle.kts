import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val buildDefines = (project.findProperty("dart-defines") as? String)
    ?.split(",")?.mapNotNull { entry ->
        val decoded = String(Base64.getDecoder().decode(entry))
        val parts = decoded.split("=", limit = 2)
        if (parts.size == 2) parts[0] to parts[1] else null
    }?.toMap() ?: emptyMap()
val releaseKeys = Properties()
val releaseKeysFile = rootProject.file("key.properties")
if (releaseKeysFile.exists()) releaseKeysFile.inputStream().use { releaseKeys.load(it) }

android {
    namespace = "com.pocketmayhem.pocket_mayhem"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.pocketmayhem.pocket_mayhem"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 24
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["admobAppId"] = buildDefines["ADMOB_ANDROID_APP_ID"]
            ?: "ca-app-pub-3940256099942544~3347511713"
    }

    signingConfigs {
        if (releaseKeysFile.exists()) {
            create("production") {
                keyAlias = releaseKeys.getProperty("keyAlias")
                keyPassword = releaseKeys.getProperty("keyPassword")
                storeFile = file(releaseKeys.getProperty("storeFile"))
                storePassword = releaseKeys.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // A production upload must use the owner's private upload key.
            // Without key.properties this remains unsigned, never debug-signed.
            signingConfig = signingConfigs.findByName("production")
        }
    }
}

flutter {
    source = "../.."
}
