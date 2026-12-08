import 'json_cache.dart';

/// A [JsonCache] in memory: for tests and USE_FAKES=true.
class MemoryJsonCache implements JsonCache {
  final _data = <String, Map<String, Object?>>{};

  @override
  Future<Map<String, Object?>?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, Map<String, Object?> json) async =>
      _data[key] = json;
}
