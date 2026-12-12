import 'theme_preference.dart';

abstract interface class SettingsRepository {
  Future<ThemePreference> loadThemeMode();

  Future<void> saveThemeMode(ThemePreference mode);
}
