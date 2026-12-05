fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

### version

```sh
[bundle exec] fastlane version
```

Print the version name and build number

### check_listing

```sh
[bundle exec] fastlane check_listing
```

Check the store listings: every file in every language, within the stores' limits

----


## Android

### android build

```sh
[bundle exec] fastlane android build
```

Build the app bundle and APK of a flavor: fastlane android build flavor:prod

----


## iOS

### ios build

```sh
[bundle exec] fastlane ios build
```

Build the iOS app of a flavor without signing: fastlane ios build flavor:dev

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
