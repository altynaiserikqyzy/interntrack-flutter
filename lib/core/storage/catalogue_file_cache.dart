import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class CachedCatalogue {
  const CachedCatalogue({required this.jobs, required this.savedAt});

  final List<Object?> jobs;
  final DateTime savedAt;

  Duration get age => DateTime.now().difference(savedAt);

  bool isStale([Duration maxAge = const Duration(hours: 1)]) => age > maxAge;
}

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
