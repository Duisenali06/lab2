import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'photo_store.dart';

/// Phones: the picked photo is copied into getApplicationDocumentsDirectory()
/// and its path is kept in shared_preferences (R32).
///
/// image_picker returns a file in the cache directory, which the OS may
/// clear — that is why the copy is needed.
class FilePhotoStore implements PhotoStore {
  FilePhotoStore(this._prefs);

  static const _pathKey = 'profile_photo_path';

  final SharedPreferences _prefs;

  @override
  Future<Uint8List?> load() async {
    final path = _prefs.getString(_pathKey);
    if (path == null) return null;
    final file = File(path);
    return await file.exists() ? file.readAsBytes() : null;
  }

  @override
  Future<Uint8List> save(XFile picked) async {
    final dir = await getApplicationDocumentsDirectory();
    final target = File('${dir.path}/profile_photo.jpg');
    final bytes = await picked.readAsBytes();
    await target.writeAsBytes(bytes);
    await _prefs.setString(_pathKey, target.path);
    return bytes;
  }

  @override
  Future<void> clear() async {
    final path = _prefs.getString(_pathKey);
    if (path != null) {
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
    await _prefs.remove(_pathKey);
  }
}
