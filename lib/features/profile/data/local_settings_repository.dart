import 'package:interntrack_flutter/core/storage/prefs_store.dart';

import '../domain/settings_repository.dart';
import '../domain/theme_preference.dart';

class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository({required this.prefsStore});

  final PrefsStore prefsStore;

  @override
  Future<ThemePreference> loadThemeMode() async {
    final savedValue = await prefsStore.readThemeModeName();
    return ThemePreference.values.firstWhere(
      (mode) => mode.name == savedValue,
      orElse: () => ThemePreference.system,
    );
  }

  @override
  Future<void> saveThemeMode(ThemePreference mode) =>
      prefsStore.writeThemeModeName(mode.name);
}
