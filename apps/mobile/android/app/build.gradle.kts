import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // Screenshots of the home screen widget, drawn by Robolectric and kept
    // in src/test/screenshots: verifyRoborazziDebug fails when one changes.
    id("io.github.takahirom.roborazzi")
}

roborazzi {
    outputDir.set(file("src/test/screenshots"))
}

// The upload key is read from android/key.properties, which is never
// committed: the release workflow writes it from the secrets of the `release`
// environment. Without it, release builds fall back to the debug key so
// `flutter run --release` keeps working, and tool/check_release_signature.sh
// stops such a build from being shipped. A store release says so with
// ORDOCART_RELEASE=true (or -Pordocart.release=true): then a missing
// key.properties fails the build instead of signing it with the debug key.
val keystorePropertiesFile = rootProject.file("key.properties")
val storeReleaseRequested =
    providers.environmentVariable("ORDOCART_RELEASE").orNull == "true" ||
        providers.gradleProperty("ordocart.release").orNull == "true"
if (storeReleaseRequested && !keystorePropertiesFile.exists()) {
    throw GradleException(
        "A store release must be signed with the upload key, " +
            "but ${keystorePropertiesFile.path} is missing.",
    )
}
val keystoreProperties =
    Properties().apply {
        if (keystorePropertiesFile.exists()) {
            FileInputStream(keystorePropertiesFile).use { load(it) }
        }
    }

android {
    namespace = "tech.vinceamstoutz.ordocart"
    // receive_sharing_intent compiles against Android 17's APIs, so the app
    // must too. Only what the code is checked against: the target, and so
    // how the app behaves, stays Flutter's.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "tech.vinceamstoutz.ordocart"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // A snapshot (CI's build from main, -Psnapshot=true) has an
        // application id of its own, so it installs beside the store app
        // instead of replacing it. Store builds never set the property.
        if (project.findProperty("snapshot") == "true") {
            applicationIdSuffix = ".snapshot"
        }
    }

    signingConfigs {
        create("upload") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = keystoreProperties.getProperty("storeFile")?.let { file(it) }
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    // The home screen widget is tested on the JVM against Robolectric's
    // Android, which needs the app's resources to draw its layout.
    testOptions {
        unitTests.isIncludeAndroidResources = true
    }

    buildTypes {
        release {
            signingConfig =
                signingConfigs.getByName(
                    if (keystorePropertiesFile.exists()) "upload" else "debug",
                )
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

dependencies {
    testImplementation("androidx.test:core:1.7.0")
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.robolectric:robolectric:4.18.1")
    testImplementation("io.github.takahirom.roborazzi:roborazzi:1.82.0")
}
