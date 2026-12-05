plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.ordertag.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.ordertag.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    // Name the APK `order-tag-<buildType><versionName>.apk`, e.g. order-tag-release1.0.0.apk.
    // Lands in build/app/outputs/apk/<buildType>/. Flutter's own copy in
    // build/app/outputs/flutter-apk/ stays `app-<buildType>.apk` because the
    // flutter tool looks for that name.
    applicationVariants.all {
        val variant = this
        outputs.all {
            (this as com.android.build.gradle.api.ApkVariantOutput).outputFileName =
                "order-tag-${variant.buildType.name}${variant.versionName}.apk"
        }
    }
}

flutter {
    source = "../.."
}
