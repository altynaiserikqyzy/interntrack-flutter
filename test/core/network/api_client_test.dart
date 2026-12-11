import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/core/network/api_client.dart';

void main() {
  group('ApiClient', () {
    test('GET joins URL, query and authorization headers', () async {
      late http.Request captured;
      final client = ApiClient(
        baseUrl: Uri.parse('https://example.test/api/'),
        client: MockClient((request) async {
          captured = request;
          return http.Response('{"ok":true}', 200);
        }),
        tokenProvider: () async => 'token-123',
      );

      final result = await client.getJson(
        '/internships',
        queryParameters: const {'q': 'flutter'},
      );

      expect(result, {'ok': true});
      expect(
        captured.url.toString(),
        'https://example.test/api/internships?q=flutter',
      );
      expect(captured.headers['accept'], 'application/json');
      expect(captured.headers['authorization'], 'Bearer token-123');
      client.close();
    });

    test('POST sends JSON content type, body and authorization', () async {
      late http.Request captured;
      final client = ApiClient(
        baseUrl: Uri.parse('https://example.test/api'),
        client: MockClient((request) async {
          captured = request;
          return http.Response('{"created":true}', 201);
        }),
        tokenProvider: () async => 'abc',
      );

      await client.postJson('/internships', body: const {'title': 'Flutter'});

      expect(captured.url.toString(), 'https://example.test/api/internships');
      expect(captured.headers['accept'], 'application/json');
      expect(captured.headers['content-type'], 'application/json');
      expect(captured.headers['authorization'], 'Bearer abc');
      expect(captured.body, '{"title":"Flutter"}');
      client.close();
    });

    test('401 calls unauthorized callback and throws', () async {
      var called = false;
      final client = ApiClient(
        baseUrl: Uri.parse('https://example.test/'),
        client: MockClient((_) async => http.Response('', 401)),
        onUnauthorized: () => called = true,
      );

      await expectLater(
        client.getJson('/private'),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(called, isTrue);
      client.close();
    });

    test('429 maps retry-after to RateLimitException', () async {
      final client = ApiClient(
        baseUrl: Uri.parse('https://example.test/'),
        client: MockClient(
          (_) async => http.Response('', 429, headers: {'retry-after': '7'}),
        ),
      );

      await expectLater(
        client.getJson('/limited'),
        throwsA(
          isA<RateLimitException>().having(
            (error) => error.retryAfter,
            'retryAfter',
            const Duration(seconds: 7),
          ),
        ),
      );
      client.close();
    });

    test('500 maps to HttpStatusException', () async {
      final client = ApiClient(
        baseUrl: Uri.parse('https://example.test/'),
        client: MockClient((_) async => http.Response('failed', 500)),
      );

      await expectLater(
        client.getJson('/error'),
        throwsA(
          isA<HttpStatusException>().having(
            (error) => error.statusCode,
            'statusCode',
            500,
          ),
        ),
      );
      client.close();
    });

    test('invalid JSON maps to BadResponseException', () async {
      final client = ApiClient(
        baseUrl: Uri.parse('https://example.test/'),
        client: MockClient((_) async => http.Response('not-json', 200)),
      );

      await expectLater(
        client.getJson('/bad-json'),
        throwsA(isA<BadResponseException>()),
      );
      client.close();
    });

    test('ClientException maps to OfflineException', () async {
      final client = ApiClient(
        baseUrl: Uri.parse('https://example.test/'),
        client: MockClient((_) async => throw http.ClientException('offline')),
      );

      await expectLater(
        client.getJson('/offline'),
        throwsA(isA<OfflineException>()),
      );
      client.close();
    });
  });
}
