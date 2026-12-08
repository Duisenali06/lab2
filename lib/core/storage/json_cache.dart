/// Keeps the last good answer of a repository for offline use (R30).
abstract interface class JsonCache {
  /// null when nothing was saved yet, or the saved data is unreadable.
  Future<Map<String, Object?>?> read(String key);

  Future<void> write(String key, Map<String, Object?> json);
}
