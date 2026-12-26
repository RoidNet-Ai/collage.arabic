import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

// A CI release build must carry a complete signing key. Falling back to the debug
// certificate produces an artifact that is either rejected at upload or accepted
// once and pinned to a key that must never sign anything, and nothing downstream
// can tell the difference. Local builds keep the fallback; CI does not.
val signingKeyParts = listOf("storePassword", "keyAlias", "keyPassword", "storeFile")
val missingSigningKeyParts = signingKeyParts.filter { keystoreProperties.getProperty(it).isNullOrBlank() }
val isCiBuild: Boolean = System.getenv("CI") == "true" || System.getenv("GITHUB_ACTIONS") == "true"
val releaseTaskRequested: Boolean =
    gradle.startParameter.taskNames.any { it.contains("Release", ignoreCase = true) }
if (isCiBuild && releaseTaskRequested) {
    if (!keystorePropertiesFile.exists()) {
        throw GradleException(
            "SIGNING: a CI release build has no signing key. android/key.properties is missing," +
                " so the release would be signed with the debug certificate. Missing: " +
                missingSigningKeyParts.joinToString(", ") +
                ". Set the keystore secrets (storePassword, keyAlias, keyPassword, storeFile) so" +
                " the release workflow writes a complete android/key.properties.",
        )
    }
    if (missingSigningKeyParts.isNotEmpty()) {
        throw GradleException(
            "SIGNING: a CI release build has an incomplete signing key. android/key.properties is" +
                " present and lacks: " + missingSigningKeyParts.joinToString(", ") +
                ". The release would be signed with the debug certificate.",
        )
    }
}

// Empty until the AdMob app record exists (API create blocked 403
// account-wide); the app then runs ad-free. Test publisher never allowed.
// The fallback is this app's own AdMob application id - the same one
// lib/ads/ad_config.dart declares as androidAppId, under the account's publisher
// 1953373847953177. It is a real id, not Google's test publisher: an app built
// without an injection serves into its own account rather than earning nothing.
val admobAppId: String =
    ((project.findProperty("ADMOB_APP_ID_ANDROID") as String?)?.trim()?.takeIf { it.isNotEmpty() } ?: "ca-app-pub-1953373847953177~7376905361")
        .also {
            require(!it.startsWith("ca-app-pub-3940256099942544")) {
                "ADMOB_APP_ID_ANDROID points at Google's test publisher."
            }
        }

android {
    namespace = "com.roidnet.collage.arabic"
    compileSdk = maxOf(36, flutter.compileSdkVersion)
    ndkVersion = flutter.ndkVersion

    lint {
        checkReleaseBuilds = false
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.roidnet.collage.arabic"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = maxOf(23, flutter.minSdkVersion)
        targetSdk = maxOf(36, flutter.targetSdkVersion)
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["admobAppId"] = admobAppId
    }

    buildTypes {
        release {
            // The release key comes from CI secrets (key.properties); a local
            // test build without it falls back to debug signing.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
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
