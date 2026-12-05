import org.jetbrains.kotlin.gradle.plugin.mpp.apple.XCFramework

// A Kotlin Multiplatform module: the shop's price rule, written once in Kotlin and used by the
// Android app (as a library) and the iOS app (as the framework Shared.xcframework).
plugins {
    alias(libs.plugins.kotlin.multiplatform)
    alias(libs.plugins.android.kmp.library)
}

kotlin {
    android {
        namespace = "com.minacoffee.shared"
        compileSdk = 37
        minSdk = 24
        withHostTest {} // the common tests also run on the JVM, without a device
    }

    // The iOS targets: iPhones, and the simulator on Apple silicon Macs. Building them needs macOS.
    val xcframework = XCFramework("Shared")
    listOf(iosArm64(), iosSimulatorArm64()).forEach { target ->
        target.binaries.framework {
            baseName = "Shared"
            xcframework.add(this)
        }
    }

    sourceSets {
        commonTest.dependencies {
            implementation(libs.kotlin.test)
        }
    }
}
