import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_field.dart';
import '../../core/api/json_field_exception.dart';
import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';

/// Real sign-in on dummyjson.com: POST /auth/login → 200 {"accessToken"}.
/// Wrong credentials → 400 {"message": "Invalid credentials"}.
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api, this._store);

  final ApiClient _api;
  final SecureStore _store;

  @override
  Future<bool> isSignedIn() async => await _store.readToken() != null;

  @override
  Future<void> signIn({
    required String username,
    required String password,
  }) async {
    final Object? json;
    try {
      json = await _api.post(
        '/auth/login',
        {'username': username, 'password': password, 'expiresInMins': 60},
        expect: const {200}, // dummyjson answers 200, not 201, on login
      );
    } on RequestException catch (e) {
      if (e.statusCode == 400) {
        throw const RequestException(400, 'Неверный логин или пароль');
      }
      rethrow;
    }
    if (json is! Map<String, Object?>) {
      throw BadResponseException('login: expected an object, got $json');
    }
    try {
      await _store.writeToken(JsonField.string(json, 'accessToken'));
    } on JsonFieldException catch (e) {
      throw BadResponseException('login: $e');
    }
  }

  @override
  Future<void> signOut() => _store.deleteToken();
}
