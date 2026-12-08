import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'photo_store.dart';

/// Settings that survive a restart (R20, R32).
///
/// SharedPreferences is loaded in main.dart before runApp, so the getters
/// answer synchronously and the first frame already has the right theme.
class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(this._prefs, this._photos);

  static const _themeKey = 'theme_mode';
  static const _queryKey = 'default_query';

  /// The choices of "search on start".
  static const queries = ['star', 'batman', 'matrix', 'harry potter'];

  final SharedPreferences _prefs;
  final PhotoStore _photos;
  Uint8List? _photo;
  bool _disposed = false;

  ThemeMode get themeMode {
    final name = _prefs.getString(_themeKey);
    for (final mode in ThemeMode.values) {
      if (mode.name == name) return mode;
    }
    return ThemeMode.system;
  }

  String get defaultQuery => _prefs.getString(_queryKey) ?? queries.first;

  Uint8List? get photo => _photo;

  /// Called once in main.dart before runApp.
  Future<void> loadPhoto() async => _photo = await _photos.load();

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeKey, mode.name);
    _notify();
  }

  Future<void> setDefaultQuery(String query) async {
    await _prefs.setString(_queryKey, query);
    _notify();
  }

  Future<void> setPhoto(XFile picked) async {
    _photo = await _photos.save(picked);
    _notify();
  }

  Future<void> removePhoto() async {
    await _photos.clear();
    _photo = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
