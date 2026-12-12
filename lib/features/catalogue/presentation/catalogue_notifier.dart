import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/core/domain/catalogue_cache_actions.dart';

import '../domain/catalogue_repository.dart';
import '../domain/catalogue_result.dart';
import '../domain/internship.dart';

/// Current listing format filter; [all] includes every format.
enum CatalogueFormatFilter { all, remote, hybrid, onsite }

enum CatalogueStatus { initial, loading, loaded, error }

class CatalogueNotifier extends ChangeNotifier
    implements CatalogueCacheActions {
  CatalogueNotifier({required this.repository, this.cacheClearer});

  final CatalogueRepository repository;
  final Future<void> Function()? cacheClearer;
  CatalogueStatus _status = CatalogueStatus.initial;
  List<Internship> _items = const [];
  String _query = '';
  CatalogueFormatFilter _formatFilter = CatalogueFormatFilter.all;
  bool _isFromCache = false;
  DateTime? _cachedAt;
  ApiException? _error;
  Timer? _searchDebounce;

  CatalogueStatus get status => _status;
  List<Internship> get items => List.unmodifiable(_items);
  String get query => _query;
  CatalogueFormatFilter get formatFilter => _formatFilter;
  bool get isFromCache => _isFromCache;
  DateTime? get cachedAt => _cachedAt;
  ApiException? get error => _error;

  List<Internship> get visibleItems {
    final normalizedQuery = _query.trim().toLowerCase();
    return _items
        .where((item) {
          final matchesFormat =
              _formatFilter == CatalogueFormatFilter.all ||
              item.format.name == _formatFilter.name;
          final searchable = [
            item.title,
            item.company,
            ...item.skills,
          ].join(' ').toLowerCase();
          return matchesFormat &&
              (normalizedQuery.isEmpty || searchable.contains(normalizedQuery));
        })
        .toList(growable: false);
  }

  Future<void> load() async => _fetch(forceRefresh: false, query: _query);

  Future<void> refresh() async => _fetch(forceRefresh: true, query: _query);

  @override
  Future<void> clearCache() async {
    await cacheClearer?.call();
  }

  Future<void> _fetch({
    required bool forceRefresh,
    required String query,
  }) async {
    _status = CatalogueStatus.loading;
    _error = null;
    notifyListeners();
    try {
      final CatalogueResult result = await repository.fetchInternships(
        forceRefresh: forceRefresh,
        query: query,
      );
      _items = result.items;
      _isFromCache = result.isFromCache;
      _cachedAt = result.cachedAt;
      _status = CatalogueStatus.loaded;
    } on ApiException catch (error) {
      _error = error;
      _status = CatalogueStatus.error;
    } catch (error) {
      _error = BadResponseException(
        message: 'Could not load internships: $error',
      );
      _status = CatalogueStatus.error;
    }
    notifyListeners();
  }

  void updateQuery(String value) {
    _query = value;
    notifyListeners();
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      _searchDebounce = null;
      _fetch(forceRefresh: false, query: _query);
    });
  }

  void setFormatFilter(CatalogueFormatFilter value) {
    _formatFilter = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }
}
