import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';

/// Offline sign-in for USE_FAKES=true and tests: demo / demo123 works,
/// anything else is "wrong password". Can fail on demand (R7).
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(
    this._store, {
    this.delay = const Duration(milliseconds: 400),
  });

  static const username = 'demo';
  static const password = 'demo123';

  final SecureStore _store;
  final Duration delay;

  ApiException? failWith;

  @override
  Future<bool> isSignedIn() async => await _store.readToken() != null;

  @override
  Future<void> signIn({
    required String username,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    final error = failWith;
    if (error != null) throw error;
    if (username != FakeAuthRepository.username ||
        password != FakeAuthRepository.password) {
      throw const RequestException(400, 'Неверный логин или пароль');
    }
    await _store.writeToken('fake-token');
  }

  @override
  Future<void> signOut() => _store.deleteToken();
}
