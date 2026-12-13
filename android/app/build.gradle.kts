import java.util.Properties
import org.gradle.api.GradleException

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val isReleaseTaskRequested = gradle.startParameter.taskNames.any {
    it.contains("release", ignoreCase = true)
}

if (isReleaseTaskRequested) {
    if (!keystorePropertiesFile.exists()) {
        throw GradleException("key.properties tidak ditemukan (${keystorePropertiesFile.absolutePath}).")
    }
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

gradle.taskGraph.whenReady {
    val hasReleaseTaskInGraph = allTasks.any {
        it.name.contains("release", ignoreCase = true)
    }
    if (hasReleaseTaskInGraph && !keystorePropertiesFile.exists()) {
        throw GradleException("key.properties tidak ditemukan (${keystorePropertiesFile.absolutePath}).")
    }
}

android {
    namespace = "com.example.metanoia"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "id.bsse.metanoia"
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
        create("release") {
            if (isReleaseTaskRequested) {
                val storeFilePath = keystoreProperties.getProperty("storeFile")?.trim()
                val reqKeyAlias = keystoreProperties.getProperty("keyAlias")?.trim()
                val reqKeyPassword = keystoreProperties.getProperty("keyPassword")?.trim()
                val reqStorePassword = keystoreProperties.getProperty("storePassword")?.trim()

                if (storeFilePath.isNullOrEmpty() ||
                    reqKeyAlias.isNullOrEmpty() ||
                    reqKeyPassword.isNullOrEmpty() ||
                    reqStorePassword.isNullOrEmpty()
                ) {
                    throw GradleException(
                        "key.properties harus berisi storePassword, keyPassword, keyAlias, dan storeFile."
                    )
                }

                val appRelativeStore = file(storeFilePath)
                val rootRelativeStore = rootProject.file(storeFilePath)
                storeFile = if (appRelativeStore.exists() || !rootRelativeStore.exists()) {
                    appRelativeStore
                } else {
                    rootRelativeStore
                }
                storePassword = reqStorePassword
                keyAlias = reqKeyAlias
                keyPassword = reqKeyPassword
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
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
