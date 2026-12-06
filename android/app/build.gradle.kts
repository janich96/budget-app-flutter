import java.util.Properties

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing key: android/key.properties + keystore (both gitignored).
// In CI they are created from GitHub secrets. Without them, release builds
// fall back to the debug key.
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}
val hasReleaseKeystore = keystoreProperties.getProperty("storeFile") != null

android {
    namespace = "com.antigravity.budget.budget_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_21
        targetCompatibility = JavaVersion.VERSION_21
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.antigravity.budget.budget_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Две сборки из одного кода:
    // * phone — приложение для телефона (lib/main.dart);
    // * wear  — компаньон для часов Wear OS (lib/main_wear.dart): остаток по категориям
    //   и быстрая запись трат, данные — через телефон (Wearable Data Layer).
    // У обеих один applicationId и одна подпись — иначе Data Layer не свяжет их между собой.
    //   flutter build apk --flavor phone
    //   flutter build apk --flavor wear -t lib/main_wear.dart
    flavorDimensions += "device"
    productFlavors {
        create("phone") {
            dimension = "device"
        }
        create("wear") {
            dimension = "device"
            // Wear OS 3 и новее.
            minSdk = 30
            // У APK часов и телефона в одной карточке Google Play должны быть разные versionCode.
            versionCode = 1_000_000_000 + flutter.versionCode
        }
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                storeFile = rootProject.file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (hasReleaseKeystore) "release" else "debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_21
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Wearable Data Layer: обмен данными между телефоном и часами.
    implementation("com.google.android.gms:play-services-wearable:19.0.0")
    // FileProvider: передаёт скачанное обновление системному установщику (только телефон).
    "phoneImplementation"("androidx.core:core-ktx:1.13.1")
    // Плитка и усложнение «Осталось» на часах (Material 3 Expressive для плиток).
    "wearImplementation"("androidx.wear.tiles:tiles:1.6.2")
    "wearImplementation"("androidx.wear.protolayout:protolayout:1.4.2")
    "wearImplementation"("androidx.wear.protolayout:protolayout-material3:1.4.2")
    "wearImplementation"("androidx.wear.watchface:watchface-complications-data-source:1.3.0")
    "wearImplementation"("androidx.concurrent:concurrent-futures:1.3.0")
}
