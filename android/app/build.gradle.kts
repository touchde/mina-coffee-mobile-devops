// The app module: how to build the native Android app, and the libraries it uses.
plugins {
    alias(libs.plugins.android.application)
    alias(libs.plugins.compose.compiler)
    alias(libs.plugins.serialization)
}

// The build number is the number of commits, as for the Flutter app: it grows with every merge.
// CI must clone the whole history (fetch-depth: 0).
val commitCount = providers.exec { commandLine("git", "rev-list", "--count", "HEAD") }
    .standardOutput.asText.map { it.trim().toInt() }

android {
    namespace = "com.minacoffee.android"
    compileSdk = 37

    defaultConfig {
        applicationId = "com.minacoffee.android"
        minSdk = 24
        targetSdk = 37
        versionCode = commitCount.get()
        versionName = "0.1.0"
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
    }

    // dev talks to a server on the developer's computer (adb reverse), prod to the real one.
    flavorDimensions += "environment"
    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev" // dev and prod install side by side
            buildConfigField("String", "API_URL", "\"http://localhost:4000/graphql\"")
            resValue("string", "app_name", "Mina Coffee Dev")
        }
        create("prod") {
            dimension = "environment"
            buildConfigField("String", "API_URL", "\"https://api.minacoffee.example/graphql\"")
            resValue("string", "app_name", "Mina Coffee")
        }
    }

    // The upload key, from the environment: CI writes it from the production environment's
    // secrets (section 4). Without it, release builds are signed with the debug key.
    val keystorePath = System.getenv("ANDROID_KEYSTORE_PATH")
    signingConfigs {
        if (keystorePath != null) {
            create("upload") {
                storeFile = file(keystorePath)
                storePassword = System.getenv("ANDROID_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("ANDROID_KEY_ALIAS")
                keyPassword = System.getenv("ANDROID_KEYSTORE_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = true // shrink and obfuscate the code
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
            signingConfig = signingConfigs.findByName("upload") ?: signingConfigs.getByName("debug")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_21
        targetCompatibility = JavaVersion.VERSION_21
    }

    buildFeatures {
        compose = true
        buildConfig = true // BuildConfig.API_URL and the version
        resValues = true // each flavor's app name
    }

    testOptions {
        unitTests.isIncludeAndroidResources = true // Robolectric needs the app's resources
    }

    lint {
        warningsAsErrors = true // a new warning fails the build, as in the Flutter app's analyzer
        abortOnError = true
        // Newer library versions appear every week; Dependabot handles them, not the lint check.
        disable += setOf("GradleDependency", "AndroidGradlePluginVersion", "NewerVersionAvailable")
        // lifecycle-runtime ships lint checks built for an older lint; lint skips them and says so.
        disable += "ObsoleteLintCustomCheck"
    }
}

dependencies {
    implementation(project(":shared")) // the price rule, shared with the iOS app
    implementation(platform(libs.compose.bom))
    implementation(libs.compose.material3)
    implementation(libs.activity.compose)
    implementation(libs.lifecycle.runtime.compose)
    implementation(libs.coroutines.android)
    implementation(libs.serialization.json)
    implementation(libs.okhttp)

    testImplementation(libs.junit)
    testImplementation(libs.robolectric)
    testImplementation(libs.coroutines.test)
    testImplementation(libs.okhttp.mockwebserver)
    testImplementation(platform(libs.compose.bom))
    testImplementation(libs.compose.ui.test.junit4)
    debugImplementation(libs.compose.ui.test.manifest)

    androidTestImplementation(platform(libs.compose.bom))
    androidTestImplementation(libs.compose.ui.test.junit4)
    androidTestImplementation(libs.test.runner)
    androidTestImplementation(libs.test.ext.junit)
    // Compose's test library brings an older Espresso, which fails on Android 17; this one works.
    androidTestImplementation(libs.espresso.core)
}
