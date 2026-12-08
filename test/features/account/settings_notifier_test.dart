import 'dart:typed_data';

import 'package:afisha/features/account/prefs_photo_store.dart';
import 'package:afisha/features/account/settings_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A "restart" = a new notifier over the same stored preferences.
Future<SettingsNotifier> start() async {
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsNotifier(prefs, PrefsPhotoStore(prefs));
  await settings.loadPhoto();
  return settings;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('defaults: system theme, first query, no photo', () async {
    final s = await start();
    expect(s.themeMode, ThemeMode.system);
    expect(s.defaultQuery, SettingsNotifier.queries.first);
    expect(s.photo, isNull);
  });

  test('theme and start query survive a restart', () async {
    final before = await start();
    await before.setThemeMode(ThemeMode.dark);
    await before.setDefaultQuery('matrix');

    final after = await start();
    expect(after.themeMode, ThemeMode.dark);
    expect(after.defaultQuery, 'matrix');
  });

  test('the photo survives a restart, remove clears it', () async {
    final bytes = Uint8List.fromList([1, 2, 3, 4]);
    final before = await start();
    await before.setPhoto(XFile.fromData(bytes, name: 'me.jpg'));

    final after = await start();
    expect(after.photo, bytes);

    await after.removePhoto();
    expect((await start()).photo, isNull);
  });

  test('a broken stored theme falls back to system', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'purple'});
    expect((await start()).themeMode, ThemeMode.system);
  });
}
