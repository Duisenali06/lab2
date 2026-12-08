import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'secure_store.dart';

/// The token in the platform's secure storage (R29): Keychain on iOS,
/// encrypted storage on Android, encrypted localStorage on the web.
/// Never in shared_preferences, never in a file.
class FlutterSecureStore implements SecureStore {
  FlutterSecureStore([this._storage = const FlutterSecureStorage()]);

  static const _key = 'auth_token';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readToken() => _storage.read(key: _key);

  @override
  Future<void> writeToken(String token) =>
      _storage.write(key: _key, value: token);

  @override
  Future<void> deleteToken() => _storage.delete(key: _key);
}
