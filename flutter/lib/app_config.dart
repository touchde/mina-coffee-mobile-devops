// What the server tells the app when it starts: feature flags, and the oldest version that may order.

class AppConfig {
  const AppConfig({required this.flags, required this.minimumVersion});

  /// Used when the server cannot be asked (a server older than 1.3.0, or no network):
  /// every feature on, and no version too old.
  static const defaults = AppConfig(flags: {}, minimumVersion: '0.0.0');

  final Map<String, bool> flags;
  final String minimumVersion;

  /// A flag the server does not mention is on, so a new feature needs no server change.
  bool isEnabled(String flag) => flags[flag] ?? true;

  factory AppConfig.fromJson(Map<String, dynamic> json) => AppConfig(
    flags: {
      for (final flag in json['flags'] as List<dynamic>)
        (flag as Map<String, dynamic>)['name'] as String:
            flag['enabled'] as bool,
    },
    minimumVersion: json['minimumVersion'] as String,
  );
}

/// Whether [version] ("0.4.0 (52)") is older than [minimum] ("0.4.1").
/// A build without a version ("development build") is never too old.
bool isOlder(String version, String minimum) {
  final match = RegExp(r'^(\d+)\.(\d+)\.(\d+)').firstMatch(version);
  if (match == null) return false;
  final mine = [for (var i = 1; i <= 3; i++) int.parse(match.group(i)!)];
  final oldest = minimum.split('.').map(int.parse).toList();
  for (var i = 0; i < 3; i++) {
    if (mine[i] != oldest[i]) return mine[i] < oldest[i];
  }
  return false;
}
