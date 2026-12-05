// The native Android app's Gradle build, with the Kotlin Multiplatform module shared/ that the
// iOS app uses too. It is separate from flutter/: the Flutter app shares only the server.
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "MinaCoffeeAndroid"

include(":app")
include(":shared") // Kotlin Multiplatform: used by app/ and by the iOS app in ios/
