import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'auth_repository.dart';

/// Whether the user is signed in, and the state of the login form (R17).
class AuthNotifier extends ChangeNotifier {
  /// [signedIn] is read from secure storage in main.dart before runApp,
  /// so the first screen is right from the first frame (R28).
  AuthNotifier(this._repository, {required this._signedIn});

  final AuthRepository _repository;

  bool _signedIn;
  bool _inFlight = false;
  ApiException? _error;
  bool _disposed = false;

  bool get signedIn => _signedIn;
  bool get inFlight => _inFlight;
  ApiException? get error => _error;

  /// true on success. A second tap while in flight sends nothing (R26).
  Future<bool> signIn(String username, String password) async {
    if (_inFlight) return false;
    _inFlight = true;
    _error = null;
    _notify();
    try {
      await _repository.signIn(username: username, password: password);
      _signedIn = true;
    } on ApiException catch (e) {
      _error = e;
    } finally {
      _inFlight = false;
      _notify();
    }
    return _signedIn;
  }

  /// Deletes the token (R29).
  Future<void> signOut() async {
    await _repository.signOut();
    _signedIn = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
