import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Where the profile photo is kept so it survives a restart (R32).
abstract interface class PhotoStore {
  Future<Uint8List?> load();

  /// Keeps a copy of [picked] and returns its bytes to show.
  Future<Uint8List> save(XFile picked);

  Future<void> clear();
}
