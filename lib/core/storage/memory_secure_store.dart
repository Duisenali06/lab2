import 'secure_store.dart';

/// A [SecureStore] kept in memory: for tests and for USE_FAKES=true.
class MemorySecureStore implements SecureStore {
  MemorySecureStore([this._token]);

  String? _token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> writeToken(String token) async => _token = token;

  @override
  Future<void> deleteToken() async => _token = null;
}
