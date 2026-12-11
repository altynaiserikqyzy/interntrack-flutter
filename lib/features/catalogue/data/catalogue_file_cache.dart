import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:interntrack_flutter/core/api/api_exception.dart';

import '../domain/internship.dart';

class CachedCatalogue {
  CachedCatalogue({required List<Internship> items, required this.cachedAt})
    : items = List<Internship>.unmodifiable(items);

  final List<Internship> items;
  final DateTime cachedAt;
}

class CatalogueFileCache {
  CatalogueFileCache({
    this.directory,
    Future<Directory> Function()? directoryProvider,
  }) : _directoryProvider =
           directoryProvider ?? getApplicationDocumentsDirectory;

  static const _fileName = 'internships_cache.json';
  final Directory? directory;
  final Future<Directory> Function() _directoryProvider;

  Future<File> _file() async {
    final targetDirectory = directory ?? await _directoryProvider();
    return File('${targetDirectory.path}${Platform.pathSeparator}$_fileName');
  }

  Future<CachedCatalogue?> read() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) return null;
      final rawItems = decoded['items'];
      final cachedAt = DateTime.tryParse('${decoded['cachedAt']}');
      if (rawItems is! List<Object?> || cachedAt == null) return null;
      final items = rawItems
          .map(
            (item) => Internship.fromJson(
              item is Map<String, dynamic>
                  ? item
                  : throw BadResponseException.field(
                      'items',
                      expected: 'object',
                      actual: item,
                    ),
            ),
          )
          .toList(growable: false);
      return CachedCatalogue(items: items, cachedAt: cachedAt);
    } on FormatException {
      return null;
    } on FileSystemException {
      return null;
    } on ApiException {
      return null;
    }
  }

  Future<void> write(List<Internship> items, {DateTime? cachedAt}) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    final temporaryFile = File('${file.path}.tmp');
    await temporaryFile.writeAsString(
      jsonEncode({
        'cachedAt': (cachedAt ?? DateTime.now()).toIso8601String(),
        'items': items.map((item) => item.toJson()).toList(growable: false),
      }),
      flush: true,
    );
    if (await file.exists()) await file.delete();
    await temporaryFile.rename(file.path);
  }

  Future<void> clear() async {
    final file = await _file();
    if (await file.exists()) await file.delete();
  }
}
