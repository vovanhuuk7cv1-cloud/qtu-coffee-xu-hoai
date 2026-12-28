import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Khóa ký của nhóm nằm trong android/key.properties (không đưa lên GitHub).
// Chưa có tệp này thì dùng khóa thử nghiệm.
val khoaKy = Properties().apply {
    val tep = rootProject.file("key.properties")
    if (tep.exists()) tep.inputStream().use { load(it) }
}

android {
    namespace = "vn.edu.qtu.qtu_coffee"
    compileSdk = 37 // flutter_local_notifications yêu cầu từ 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true // cần cho flutter_local_notifications
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "vn.edu.qtu.qtu_coffee"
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
    }

    signingConfigs {
        if (khoaKy.containsKey("storeFile")) {
            create("release") {
                storeFile = rootProject.file(khoaKy.getProperty("storeFile"))
                storePassword = khoaKy.getProperty("storePassword")
                keyAlias = khoaKy.getProperty("keyAlias")
                keyPassword = khoaKy.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig =
                signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
