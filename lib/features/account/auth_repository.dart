/// Signing in and out (R9, R29).
///
/// The token goes from the server straight into SecureStore; this interface
/// never returns it, so no screen or notifier can see it.
abstract interface class AuthRepository {
  Future<bool> isSignedIn();

  Future<void> signIn({required String username, required String password});

  Future<void> signOut();
}
