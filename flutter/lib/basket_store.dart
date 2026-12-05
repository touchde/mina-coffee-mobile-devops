// Where the app keeps the basket between launches, so a customer who closes the app finds it again.
// Saved as JSON with a format number: {"format":1,"lines":{"latte":2}}. A later version that
// changes the shape raises the number and converts what older versions saved.
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

abstract class BasketStore {
  /// The saved basket: menu item ids and how many; empty when nothing was saved.
  Future<Map<String, int>> read();
  Future<void> write(Map<String, int> lines);
}

/// The basket as JSON in shared preferences (Android SharedPreferences, iOS NSUserDefaults).
/// It is not secret, so it does not need the Keystore or Keychain.
class PrefsBasketStore implements BasketStore {
  static const _key = 'basket';
  final _prefs = SharedPreferencesAsync();

  @override
  Future<Map<String, int>> read() async =>
      decodeBasket(await _prefs.getString(_key));

  @override
  Future<void> write(Map<String, int> lines) =>
      _prefs.setString(_key, jsonEncode({'format': 1, 'lines': lines}));
}

/// Reads what [PrefsBasketStore] saved. Anything it cannot read (a format from a newer
/// version, or damaged data) gives an empty basket rather than an error.
Map<String, int> decodeBasket(String? saved) {
  if (saved == null) return {};
  try {
    final json = jsonDecode(saved) as Map<String, dynamic>;
    if (json['format'] != 1) return {};
    return (json['lines'] as Map<String, dynamic>).cast<String, int>();
  } on Object {
    return {};
  }
}

/// Keeps the basket in memory only: for tests.
class MemoryBasketStore implements BasketStore {
  MemoryBasketStore([Map<String, int>? saved]) : saved = {...?saved};

  Map<String, int> saved;

  @override
  Future<Map<String, int>> read() async => {...saved};

  @override
  Future<void> write(Map<String, int> lines) async => saved = {...lines};
}
