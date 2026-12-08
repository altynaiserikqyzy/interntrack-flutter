import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Last successfully loaded catalogue plus the time it was saved.
/// [jobs] is raw JSON: parsing into `RemoteJob` belongs to the feature.
class CachedCatalogue {
  const CachedCatalogue({required this.jobs, required this.savedAt});

  final List<Object?> jobs;
  final DateTime savedAt;

  Duration get age => DateTime.now().difference(savedAt);

  /// Used for the "stale data" banner.
  bool isStale([Duration maxAge = const Duration(hours: 1)]) => age > maxAge;
}

/// JSON file cache in the app documents directory, for offline mode.
class CatalogueFileCache {
  CatalogueFileCache({Future<Directory> Function()? directoryProvider})
    : _directoryProvider =
          directoryProvider ?? getApplicationDocumentsDirectory;

  static const String _fileName = 'catalogue_cache.json';

  final Future<Directory> Function() _directoryProvider;

  Future<File> _file() async {
    final dir = await _directoryProvider();
    return File('${dir.path}${Platform.pathSeparator}$_fileName');
  }

  /// Returns null if there is no cache or the file is corrupted.
  Future<CachedCatalogue?> read() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;

      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) return null;

      final jobs = decoded['jobs'];
      final savedAt = DateTime.tryParse('${decoded['savedAt']}');
      if (jobs is! List<Object?> || savedAt == null) return null;

      return CachedCatalogue(jobs: jobs, savedAt: savedAt);
    } on FormatException {
      return null;
    } on FileSystemException {
      return null;
    }
  }

  /// Writes through a temp file + rename, so a crash cannot leave half a file.
  Future<void> write(List<Object?> jobs, {DateTime? savedAt}) async {
    final file = await _file();
    final tmp = File('${file.path}.tmp');
    final payload = jsonEncode({
      'savedAt': (savedAt ?? DateTime.now()).toIso8601String(),
      'jobs': jobs,
    });
    await tmp.writeAsString(payload, flush: true);
    await tmp.rename(file.path);
  }

  Future<void> clear() async {
    final file = await _file();
    if (await file.exists()) await file.delete();
  }
}
