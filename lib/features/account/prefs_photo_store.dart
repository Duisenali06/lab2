import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'photo_store.dart';

/// The web has no file system: a small photo (the picker resizes it to
/// 512 px) is kept as base64 in localStorage through shared_preferences.
class PrefsPhotoStore implements PhotoStore {
  PrefsPhotoStore(this._prefs);

  static const _key = 'profile_photo_base64';

  final SharedPreferences _prefs;

  @override
  Future<Uint8List?> load() async {
    final text = _prefs.getString(_key);
    if (text == null) return null;
    try {
      return base64Decode(text);
    } on FormatException {
      return null;
    }
  }

  @override
  Future<Uint8List> save(XFile picked) async {
    final bytes = await picked.readAsBytes();
    await _prefs.setString(_key, base64Encode(bytes));
    return bytes;
  }

  @override
  Future<void> clear() => _prefs.remove(_key);
}
