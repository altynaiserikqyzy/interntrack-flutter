import 'package:interntrack_flutter/core/storage/secure_store.dart';

import '../domain/auth_repository.dart';
import '../domain/auth_session.dart';

/// Fake authentication repository that persists its token securely.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({SecureStore? secureStore})
    : _secureStore = secureStore ?? SecureStore();

  final SecureStore _secureStore;

  static const _tokenPrefix = 'fake-token:';

  @override
  Future<AuthSession> login(String email, String password) async {
    final normalizedEmail = email.trim();

    if (normalizedEmail.isEmpty || password.trim().isEmpty) {
      throw const FormatException('Email and password must not be empty.');
    }

    final token = '$_tokenPrefix$normalizedEmail';
    await _secureStore.writeAuthToken(token);

    return AuthSession(email: normalizedEmail, token: token);
  }

  @override
  Future<AuthSession?> restoreSession() async {
    final token = await _secureStore.readAuthToken();

    if (token == null || !token.startsWith(_tokenPrefix)) {
      return null;
    }

    final email = token.substring(_tokenPrefix.length).trim();
    if (email.isEmpty) {
      return null;
    }

    return AuthSession(email: email, token: token);
  }

  @override
  Future<void> logout() => _secureStore.deleteAuthToken();
}
