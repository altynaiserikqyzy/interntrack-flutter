import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/core/network/api_client.dart';
import 'package:interntrack_flutter/features/catalogue/data/catalogue_file_cache.dart';
import 'package:interntrack_flutter/features/catalogue/data/remote_catalogue_repository.dart';
import 'package:interntrack_flutter/features/catalogue/domain/internship.dart';

void main() {
  late Directory tempDirectory;
  late CatalogueFileCache cache;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'interntrack_catalogue_test_',
    );
    cache = CatalogueFileCache(directory: tempDirectory);
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  test('file cache preserves internship data and timestamp', () async {
    final cachedAt = DateTime.utc(2026, 12, 10);
    final item = _sampleInternship();

    await cache.write([item], cachedAt: cachedAt);
    final result = await cache.read();

    expect(result, isNotNull);
    expect(result!.items.single.id, item.id);
    expect(result.items.single.skills, item.skills);
    expect(result.cachedAt, cachedAt);
  });

  test('remote repository saves successful response to cache', () async {
    final apiClient = ApiClient(
      baseUrl: Uri.parse('https://example.test/api/'),
      client: MockClient(
        (_) async =>
            http.Response(jsonEncode([_sampleInternship().toJson()]), 200),
      ),
    );
    final repository = RemoteCatalogueRepository(
      apiClient: apiClient,
      cache: cache,
    );

    final result = await repository.fetchInternships();

    expect(result.isFromCache, isFalse);
    expect(result.items.single.id, 'flutter');
    expect((await cache.read())!.items.single.id, 'flutter');
    apiClient.close();
  });

  test('remote repository sends the search term to the backend', () async {
    String? requestedSearch;
    final apiClient = ApiClient(
      baseUrl: Uri.parse('https://example.test/api/'),
      client: MockClient((request) async {
        requestedSearch = request.url.queryParameters['search'];
        return http.Response(jsonEncode([_sampleInternship().toJson()]), 200);
      }),
    );
    final repository = RemoteCatalogueRepository(
      apiClient: apiClient,
      cache: cache,
    );

    await repository.fetchInternships(query: 'Flutter');

    expect(requestedSearch, 'Flutter');
    apiClient.close();
  });

  test('offline repository returns cached internships', () async {
    final item = _sampleInternship();
    final cachedAt = DateTime.utc(2026, 12, 10);
    await cache.write([item], cachedAt: cachedAt);
    final apiClient = ApiClient(
      baseUrl: Uri.parse('https://example.test/api/'),
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    final repository = RemoteCatalogueRepository(
      apiClient: apiClient,
      cache: cache,
    );

    final result = await repository.fetchInternships(forceRefresh: true);

    expect(result.isFromCache, isTrue);
    expect(result.items.single.id, item.id);
    expect(result.cachedAt, cachedAt);
    apiClient.close();
  });

  test('offline repository rethrows when cache is empty', () async {
    final apiClient = ApiClient(
      baseUrl: Uri.parse('https://example.test/api/'),
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    final repository = RemoteCatalogueRepository(
      apiClient: apiClient,
      cache: cache,
    );

    await expectLater(
      repository.fetchInternships(),
      throwsA(isA<OfflineException>()),
    );
    apiClient.close();
  });
}

Internship _sampleInternship() => Internship(
  id: 'flutter',
  title: 'Flutter Intern',
  company: 'Example Co',
  location: 'Remote',
  format: InternshipFormat.remote,
  stipend: 'Paid',
  deadline: DateTime.utc(2027, 1, 10),
  description: 'Build apps.',
  skills: const ['Flutter', 'Dart'],
);
