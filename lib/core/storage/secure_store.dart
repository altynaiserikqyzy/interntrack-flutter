import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores authentication credentials using the platform's secure storage.
class SecureStore {
  SecureStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _authTokenKey = 'authToken';
  final FlutterSecureStorage _storage;

  Future<String?> readAuthToken() => _storage.read(key: _authTokenKey);

  Future<void> writeAuthToken(String token) =>
      _storage.write(key: _authTokenKey, value: token);

  Future<void> deleteAuthToken() => _storage.delete(key: _authTokenKey);
}
