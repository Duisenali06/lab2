/// Where the auth token lives (R9, R29).
///
/// Only [ApiClient] and the auth repository talk to it: no screen and no other
/// repository ever sees the token. The real implementation on top of
/// flutter_secure_storage comes with the login step.
abstract interface class SecureStore {
  Future<String?> readToken();

  Future<void> writeToken(String token);

  Future<void> deleteToken();
}
