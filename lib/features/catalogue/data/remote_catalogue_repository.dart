import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/core/network/api_client.dart';

import '../domain/catalogue_repository.dart';
import '../domain/catalogue_result.dart';
import '../domain/internship.dart';
import 'catalogue_file_cache.dart';

class RemoteCatalogueRepository implements CatalogueRepository {
  RemoteCatalogueRepository({required this.apiClient, required this.cache});

  final ApiClient apiClient;
  final CatalogueFileCache cache;

  @override
  Future<CatalogueResult> fetchInternships({
    bool forceRefresh = false,
    String query = '',
  }) async {
    try {
      final normalizedQuery = query.trim();
      final data = await apiClient.getJson(
        '/internships',
        queryParameters: normalizedQuery.isEmpty
            ? null
            : {'search': normalizedQuery},
      );
      if (data is! List<Object?>) {
        throw BadResponseException.field(
          '<root>',
          expected: 'array',
          actual: data,
        );
      }
      final items = data
          .map(
            (entry) => Internship.fromJson(
              entry is Map<String, dynamic>
                  ? entry
                  : throw BadResponseException.field(
                      '<item>',
                      expected: 'object',
                      actual: entry,
                    ),
            ),
          )
          .toList(growable: false);
      final cachedAt = DateTime.now();
      await cache.write(items, cachedAt: cachedAt);
      return CatalogueResult(
        items: items,
        isFromCache: false,
        cachedAt: cachedAt,
      );
    } on OfflineException catch (error) {
      return _readCacheOrRethrow(error);
    } on ApiTimeoutException catch (error) {
      return _readCacheOrRethrow(error);
    } on HttpStatusException catch (error) {
      if (error.isServerError) return _readCacheOrRethrow(error);
      rethrow;
    }
  }

  Future<CatalogueResult> _readCacheOrRethrow(
    ApiException originalError,
  ) async {
    final cached = await cache.read();
    if (cached == null || cached.items.isEmpty) {
      throw originalError;
    }
    return CatalogueResult(
      items: cached.items,
      isFromCache: true,
      cachedAt: cached.cachedAt,
    );
  }

  @override
  Future<Internship> fetchInternshipById(String id) async {
    final cached = await cache.read();
    final cachedMatch = cached?.items
        .where((item) => item.id == id)
        .firstOrNull;
    if (cachedMatch != null) return cachedMatch;

    final data = await apiClient.getJson(
      '/internships/${Uri.encodeComponent(id)}',
    );
    if (data is! Map<String, dynamic>) {
      throw BadResponseException.field(
        '<root>',
        expected: 'object',
        actual: data,
      );
    }
    return Internship.fromJson(data);
  }
}
