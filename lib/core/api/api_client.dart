import 'dart:async';
import 'dart:convert';
import 'dart:io' show IOException;

import 'package:http/http.dart' as http;

import 'api_exception.dart';

typedef UnauthorizedCallback = void Function();

/// Thin wrapper over [http.Client]: timeouts, JSON decoding and mapping of
/// failures to [ApiException]. Returns decoded JSON (`Map`, `List` or `null`);
/// the caller converts it to a model with [asJsonMap] / [asJsonList].
class ApiClient {
  ApiClient({
    required String baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 10),
    this.onUnauthorized,
    Map<String, String>? defaultHeaders,
  }) : _baseUrl = baseUrl.endsWith('/')
           ? baseUrl.substring(0, baseUrl.length - 1)
           : baseUrl,
       _client = httpClient ?? http.Client(),
       _defaultHeaders = defaultHeaders ?? const {};

  final String _baseUrl;
  final http.Client _client;
  final Map<String, String> _defaultHeaders;
  final Duration timeout;

  /// Called on every 401, before [UnauthorizedException] is thrown.
  /// AuthNotifier uses it to clear the token and redirect to login.
  UnauthorizedCallback? onUnauthorized;

  Future<Object?> get(
    String path, {
    Map<String, String>? query,
    Map<String, String>? headers,
  }) => _send('GET', path, query: query, headers: headers);

  Future<Object?> post(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) => _send('POST', path, body: body, headers: headers);

  Future<Object?> put(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) => _send('PUT', path, body: body, headers: headers);

  Future<Object?> delete(String path, {Map<String, String>? headers}) =>
      _send('DELETE', path, headers: headers);

  void close() => _client.close();

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    Map<String, String>? headers,
  }) async {
    final request = http.Request(method, _uri(path, query))
      ..headers.addAll({
        'Accept': 'application/json',
        if (body != null) 'Content-Type': 'application/json',
        ..._defaultHeaders,
        ...?headers,
      });
    if (body != null) request.body = jsonEncode(body);

    final http.Response response;
    try {
      final streamed = await _client.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed).timeout(timeout);
    } on TimeoutException {
      throw const ApiTimeoutException();
    } on IOException catch (e) {
      // SocketException, HandshakeException, ...
      throw OfflineException('Network error: $e');
    } on http.ClientException catch (e) {
      throw OfflineException('Network error: ${e.message}');
    }

    return _handle(response);
  }

  Object? _handle(http.Response response) {
    final status = response.statusCode;

    if (status >= 200 && status < 300) return _decode(response);

    if (status == 401) {
      onUnauthorized?.call();
      throw const UnauthorizedException();
    }

    if (status == 429) {
      final seconds = int.tryParse(response.headers['retry-after'] ?? '');
      throw RateLimitException(
        retryAfter: seconds == null ? null : Duration(seconds: seconds),
      );
    }

    throw HttpStatusException(statusCode: status, body: _snippet(response));
  }

  Object? _decode(http.Response response) {
    final text = utf8.decode(response.bodyBytes, allowMalformed: true).trim();
    if (text.isEmpty) return null;
    try {
      return jsonDecode(text);
    } on FormatException catch (e) {
      throw BadResponseException(
        message: 'Response is not valid JSON: ${e.message}',
      );
    }
  }

  String? _snippet(http.Response response) {
    final text = utf8.decode(response.bodyBytes, allowMalformed: true).trim();
    if (text.isEmpty) return null;
    return text.length <= 200 ? text : '${text.substring(0, 200)}…';
  }

  Uri _uri(String path, Map<String, String>? query) {
    final normalized = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$_baseUrl$normalized');
    return (query == null || query.isEmpty)
        ? uri
        : uri.replace(queryParameters: query);
  }
}
