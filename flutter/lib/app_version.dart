/// The version this build was made from, such as "0.2.0 (21)". The build lanes set it
/// with --dart-define; a build made without them says "development build".
const appVersion = String.fromEnvironment(
  'APP_VERSION',
  defaultValue: 'development build',
);
