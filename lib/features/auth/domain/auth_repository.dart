import 'auth_session.dart';

/// Contract for authentication operations.
abstract interface class AuthRepository {
  /// Authenticates with the supplied credentials and returns a session.
  Future<AuthSession> login(String email, String password);

  /// Restores a saved session, or returns `null` when none exists.
  Future<AuthSession?> restoreSession();

  /// Ends the current session and removes saved credentials.
  Future<void> logout();
}
