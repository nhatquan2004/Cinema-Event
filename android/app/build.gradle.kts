plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // ✅ Firebase Cloud Messaging
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.cinemaapp"

    // ✅ UPDATED: Tăng lên 36 theo yêu cầu của plugins
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // ✅ FIX: Cách đúng để enable desugaring trong Kotlin DSL
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.cinemaapp"

        // ✅ UPDATED: Tăng targetSdk lên 36
        minSdk = flutter.minSdkVersion
        targetSdk = 36

        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // ✅ Enable MultiDex
        multiDexEnabled = true
    }

    buildTypes {
        release {
            // Signing with the debug keys for now
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // ✅ Desugaring library cho Java 8+ features (Updated to 2.1.4 for flutter_local_notifications ^19.5.0)
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")

    // ✅ MultiDex support
    implementation("androidx.multidex:multidex:2.0.1")

    // ✅ Firebase Cloud Messaging
    implementation(platform("com.google.firebase:firebase-bom:33.7.0"))
    implementation("com.google.firebase:firebase-messaging-ktx")
}
