import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/core/domain/auth_actions.dart';

import '../data/fake_auth_repository.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_session.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthNotifier extends ChangeNotifier implements AuthActions {
  AuthNotifier({AuthRepository? repo, this.clearCredentials})
    : _repo = repo ?? FakeAuthRepository();

  final AuthRepository _repo;
  final Future<void> Function()? clearCredentials;

  AuthStatus _status = AuthStatus.initial;
  AuthSession? _session;
  String? _errorMessage;

  AuthStatus get status => _status;
  AuthSession? get session => _session;
  String? get errorMessage => _errorMessage;

  Future<void> restore() async {
    _setStatus(AuthStatus.loading);
    _errorMessage = null;

    try {
      _session = await _repo.restoreSession();
      _setStatus(
        _session == null
            ? AuthStatus.unauthenticated
            : AuthStatus.authenticated,
      );
    } catch (error) {
      _session = null;
      _errorMessage = _messageFor(error);
      _setStatus(AuthStatus.error);
    }
  }

  Future<void> login(String email, String password) async {
    _errorMessage = null;
    _setStatus(AuthStatus.loading);

    try {
      _session = await _repo.login(email, password);
      _setStatus(AuthStatus.authenticated);
    } catch (error) {
      _session = null;
      _errorMessage = _messageFor(error);
      _setStatus(AuthStatus.error);
    }
  }

  @override
  Future<void> logout() async {
    _errorMessage = null;
    _setStatus(AuthStatus.loading);

    try {
      await _repo.logout();
      _session = null;
      _setStatus(AuthStatus.unauthenticated);
    } catch (error) {
      _errorMessage = _messageFor(error);
      _setStatus(AuthStatus.error);
    }
  }

  void handleUnauthorized() {
    _session = null;
    _errorMessage = 'Your session has expired. Please sign in again.';
    _setStatus(AuthStatus.unauthenticated);
    unawaited(_clearExpiredCredentials());
  }

  Future<void> _clearExpiredCredentials() async {
    try {
      final credentialCleanup = clearCredentials;
      if (credentialCleanup != null) {
        await credentialCleanup();
      } else {
        await _repo.logout();
      }
    } catch (_) {
      // Keep the user signed out even if local cleanup fails.
    }
  }

  String _messageFor(Object error) {
    if (error is FormatException) return error.message;

    return switch (error) {
      OfflineException() =>
        'No internet connection. Check your connection and try again.',
      ApiTimeoutException() => 'The request took too long. Please try again.',
      UnauthorizedException() =>
        'Your session has expired. Please sign in again.',
      RateLimitException() => 'Too many requests. Please try again later.',
      BadResponseException() => 'The server returned an invalid response.',
      HttpStatusException() =>
        'The server could not complete the request. Please try again.',
      _ => 'Something went wrong. Please try again.',
    };
  }

  void _setStatus(AuthStatus status) {
    _status = status;
    notifyListeners();
  }
}
