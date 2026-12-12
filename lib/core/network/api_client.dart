import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:http/http.dart' as http;

import '../api/api_exception.dart';

typedef TokenProvider = Future<String?> Function();

class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
    this.tokenProvider,
    this.onUnauthorized,
  }) : _client = client ?? http.Client();

  final Uri baseUrl;
  final http.Client _client;
  final Duration timeout;
  final TokenProvider? tokenProvider;
  final VoidCallback? onUnauthorized;

  Future<Object?> getJson(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final headers = await _buildHeaders();

    try {
      final response = await _client
          .get(uri, headers: headers)
          .timeout(timeout);
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiTimeoutException();
    } on SocketException catch (error) {
      throw OfflineException('Network error: ${error.message}');
    } on http.ClientException catch (error) {
      throw OfflineException('Network error: ${error.message}');
    }
  }

  Future<Object?> postJson(String path, {Map<String, dynamic>? body}) async {
    final uri = _buildUri(path, null);
    final headers = await _buildHeaders(includeContentType: true);

    try {
      final response = await _client
          .post(
            uri,
            headers: headers,
            body: jsonEncode(body ?? <String, dynamic>{}),
          )
          .timeout(timeout);
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiTimeoutException();
    } on SocketException catch (error) {
      throw OfflineException('Network error: ${error.message}');
    } on http.ClientException catch (error) {
      throw OfflineException('Network error: ${error.message}');
    } on FormatException catch (error) {
      throw BadResponseException(
        message: 'Request body is not valid JSON: ${error.message}',
      );
    }
  }

  Future<Object?> putJson(String path, {Map<String, dynamic>? body}) async {
    final uri = _buildUri(path, null);
    final headers = await _buildHeaders(includeContentType: true);

    try {
      final response = await _client
          .put(
            uri,
            headers: headers,
            body: jsonEncode(body ?? <String, dynamic>{}),
          )
          .timeout(timeout);
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiTimeoutException();
    } on SocketException catch (error) {
      throw OfflineException('Network error: ${error.message}');
    } on http.ClientException catch (error) {
      throw OfflineException('Network error: ${error.message}');
    } on FormatException catch (error) {
      throw BadResponseException(
        message: 'Request body is not valid JSON: ${error.message}',
      );
    }
  }

  void close() => _client.close();

  Uri _buildUri(String path, Map<String, String>? queryParameters) {
    final normalizedPath = path.startsWith('/') ? path.substring(1) : path;
    final normalizedBaseUrl = baseUrl.path.endsWith('/')
        ? baseUrl
        : baseUrl.replace(path: '${baseUrl.path}/');
    final resolvedUri = normalizedBaseUrl.resolve(normalizedPath);

    if (queryParameters == null || queryParameters.isEmpty) {
      return resolvedUri;
    }

    return resolvedUri.replace(
      queryParameters: {...resolvedUri.queryParameters, ...queryParameters},
    );
  }

  Future<Map<String, String>> _buildHeaders({
    bool includeContentType = false,
  }) async {
    final token = await tokenProvider?.call();

    return {
      'Accept': 'application/json',
      if (includeContentType) 'Content-Type': 'application/json',
      if (token != null && token.trim().isNotEmpty)
        'Authorization': 'Bearer ${token.trim()}',
    };
  }

  Object? _decodeResponse(http.Response response) {
    final statusCode = response.statusCode;

    if (statusCode == 401) {
      onUnauthorized?.call();
      throw const UnauthorizedException();
    }

    if (statusCode == 429) {
      final retryAfterSeconds = int.tryParse(
        response.headers['retry-after'] ?? '',
      );
      throw RateLimitException(
        retryAfter: retryAfterSeconds == null
            ? null
            : Duration(seconds: retryAfterSeconds),
      );
    }

    if (statusCode < 200 || statusCode >= 300) {
      throw HttpStatusException(
        statusCode: statusCode,
        body: _responseSnippet(response),
      );
    }

    final responseBody = utf8
        .decode(response.bodyBytes, allowMalformed: true)
        .trim();

    if (responseBody.isEmpty) return null;

    try {
      return jsonDecode(responseBody);
    } on FormatException catch (error) {
      throw BadResponseException(
        message: 'Response is not valid JSON: ${error.message}',
      );
    }
  }

  String? _responseSnippet(http.Response response) {
    final body = utf8.decode(response.bodyBytes, allowMalformed: true).trim();
    if (body.isEmpty) return null;
    return body.length <= 200 ? body : '${body.substring(0, 200)}…';
  }
}
