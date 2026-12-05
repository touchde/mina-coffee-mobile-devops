/// The version this build was made from, such as "0.2.0 (31)". The Fastlane build lanes set it
/// with --dart-define; a build made without them, such as `flutter run`, says "development build".
const appVersion = String.fromEnvironment(
  'APP_VERSION',
  defaultValue: 'development build',
);
