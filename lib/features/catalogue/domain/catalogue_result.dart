import 'internship.dart';

class CatalogueResult {
  CatalogueResult({
    required List<Internship> items,
    required this.isFromCache,
    required this.cachedAt,
  }) : items = List<Internship>.unmodifiable(items);

  final List<Internship> items;
  final bool isFromCache;
  final DateTime cachedAt;
}
