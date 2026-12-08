import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'json_cache.dart';

/// The web has no documents directory: the browser's localStorage
/// (through shared_preferences) plays that role there.
class PrefsJsonCache implements JsonCache {
  PrefsJsonCache(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<Map<String, Object?>?> read(String key) async {
    final text = _prefs.getString('cache_$key');
    if (text == null) return null;
    try {
      final json = jsonDecode(text);
      return json is Map<String, Object?> ? json : null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> write(String key, Map<String, Object?> json) =>
      _prefs.setString('cache_$key', jsonEncode(json));
}
