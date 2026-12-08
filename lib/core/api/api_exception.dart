/// Every failure that can come out of the data layer.
///
/// `sealed` lets notifiers use an exhaustive `switch` without a default case.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// No connection: DNS failure, socket error, TLS error, etc.
final class OfflineException extends ApiException {
  const OfflineException([super.message = 'No network connection']);
}

/// The request did not finish within the client timeout.
final class ApiTimeoutException extends ApiException {
  const ApiTimeoutException([super.message = 'The request timed out']);
}

/// HTTP 401. [ApiClient] also calls `onUnauthorized` before throwing this.
final class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Unauthorized']);
}

/// HTTP 429. [retryAfter] is taken from the `Retry-After` header if present.
final class RateLimitException extends ApiException {
  const RateLimitException({this.retryAfter})
    : super('Too many requests, try again later');

  final Duration? retryAfter;
}

/// The response arrived, but its body is not what the model expects.
/// [field] names the problematic JSON key (null if the whole body is invalid).
final class BadResponseException extends ApiException {
  const BadResponseException({this.field, required String message})
    : super(message);

  factory BadResponseException.field(
    String field, {
    required String expected,
    Object? actual,
  }) {
    final got = actual == null ? 'null' : actual.runtimeType.toString();
    return BadResponseException(
      field: field,
      message: 'Field "$field": expected $expected, got $got',
    );
  }

  final String? field;
}

/// Any other non-2xx response (4xx except 401/429, and 5xx).
final class HttpStatusException extends ApiException {
  const HttpStatusException({required this.statusCode, String? body})
    : super(
        body == null || body == ''
            ? 'HTTP $statusCode'
            : 'HTTP $statusCode: $body',
      );

  final int statusCode;

  bool get isServerError => statusCode >= 500;
}

// ---------------------------------------------------------------------------
// Strict JSON helpers, so models can throw BadResponseException with a field.
// ---------------------------------------------------------------------------

Map<String, dynamic> asJsonMap(Object? data) {
  if (data is Map<String, dynamic>) return data;
  throw BadResponseException.field('<root>', expected: 'object', actual: data);
}

List<Object?> asJsonList(Object? data) {
  if (data is List<Object?>) return data;
  throw BadResponseException.field('<root>', expected: 'array', actual: data);
}

extension JsonFields on Map<String, dynamic> {
  String requireString(String key) {
    final v = this[key];
    if (v is String) return v;
    throw BadResponseException.field(key, expected: 'String', actual: v);
  }

  String? optionalString(String key) {
    final v = this[key];
    if (v == null) return null;
    if (v is String) return v;
    throw BadResponseException.field(key, expected: 'String?', actual: v);
  }

  /// Accepts a JSON number or a numeric string (MockAPI ids are strings).
  int requireInt(String key) {
    final v = this[key];
    if (v is int) return v;
    if (v is num && v == v.truncate()) return v.toInt();
    if (v is String) {
      final parsed = int.tryParse(v);
      if (parsed != null) return parsed;
    }
    throw BadResponseException.field(key, expected: 'int', actual: v);
  }

  DateTime requireDateTime(String key) {
    final v = this[key];
    if (v is String) {
      final parsed = DateTime.tryParse(v);
      if (parsed != null) return parsed;
    }
    throw BadResponseException.field(key, expected: 'ISO-8601 date', actual: v);
  }

  List<Object?> requireList(String key) {
    final v = this[key];
    if (v is List<Object?>) return v;
    throw BadResponseException.field(key, expected: 'List', actual: v);
  }
}
