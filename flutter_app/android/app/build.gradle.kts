plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val releaseStore = providers.environmentVariable("CS306_SIGNING_STORE").orNull
val releasePassword = providers.environmentVariable("CS306_SIGNING_PASSWORD").orNull
require((releaseStore == null) == (releasePassword == null)) {
    "Set both CS306_SIGNING_STORE and CS306_SIGNING_PASSWORD for a release certificate."
}

if (releaseStore == null && gradle.startParameter.taskNames.any {
        it.contains("release", ignoreCase = true)
    }
) {
    logger.warn("CS306 release is using the debug certificate, not the course certificate. Set CS306_SIGNING_STORE and CS306_SIGNING_PASSWORD for submission builds.")
}

android {
    namespace = "edu.dku.cs306.dku_amcs_os_simulator"
    compileSdk = flutter.compileSdkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    androidResources {
        // The native BGM player opens the already-compressed FLAC assets as file descriptors.
        noCompress += "flac"
        noCompress += listOf("task", "tflite")
    }

    defaultConfig {
        applicationId = "edu.dku.cs306.dku_amcs_os_simulator"
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (releaseStore != null) {
            create("courseRelease") {
                storeFile = file(releaseStore)
                storePassword = releasePassword
                keyAlias = "cs306"
                keyPassword = releasePassword
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (releaseStore == null) "debug" else "courseRelease")
        }
    }
}

dependencies {
    implementation("com.google.mediapipe:tasks-vision:0.10.32")
    implementation("com.microsoft.onnxruntime:onnxruntime-android:1.22.0")
}

flutter {
    source = "../.."
}
