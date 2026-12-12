import 'package:flutter/foundation.dart' show Listenable;

abstract interface class AuthActions implements Listenable {
  Future<void> logout();
}
