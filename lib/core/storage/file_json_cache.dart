import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'json_cache.dart';

/// Phones: one JSON file per key in getApplicationDocumentsDirectory().
///
/// Documents, not getTemporaryDirectory(): the OS may wipe the temporary
/// directory at any time, and this data must survive a restart (R30, R32).
class FileJsonCache implements JsonCache {
  Future<File> _file(String key) async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/cache_$key.json');
  }

  @override
  Future<Map<String, Object?>?> read(String key) async {
    final file = await _file(key);
    if (!await file.exists()) return null;
    try {
      final json = jsonDecode(await file.readAsString());
      return json is Map<String, Object?> ? json : null;
    } on FormatException {
      return null; // a broken file is the same as no cache
    }
  }

  @override
  Future<void> write(String key, Map<String, Object?> json) async {
    final file = await _file(key);
    await file.writeAsString(jsonEncode(json));
  }
}
