import 'package:shared_preferences/shared_preferences.dart';

/// Non-sensitive user settings on top of [SharedPreferencesAsync].
class PrefsStore {
  PrefsStore({SharedPreferencesAsync? prefs})
    : _prefs = prefs ?? SharedPreferencesAsync();

  static const String _darkModeKey = 'darkMode';
  static const String _themeModeKey = 'themeMode';
  static const String _defaultStageKey = 'defaultStage';
  static const String _avatarPathKey = 'avatarPath';

  final SharedPreferencesAsync _prefs;

  Future<String?> readThemeModeName() => _prefs.getString(_themeModeKey);

  Future<void> writeThemeModeName(String mode) =>
      _prefs.setString(_themeModeKey, mode);

  Future<bool> readDarkMode() async =>
      await _prefs.getBool(_darkModeKey) ?? false;

  Future<void> writeDarkMode(bool value) => _prefs.setBool(_darkModeKey, value);

  /// Stage name as a plain string (null = "all stages"). The enum lives in
  /// feature layer, which core/ is not allowed to import.
  Future<String?> readDefaultStage() => _prefs.getString(_defaultStageKey);

  Future<void> writeDefaultStage(String? stage) => stage == null
      ? _prefs.remove(_defaultStageKey)
      : _prefs.setString(_defaultStageKey, stage);

  Future<String?> readAvatarPath() => _prefs.getString(_avatarPathKey);

  Future<void> writeAvatarPath(String? path) => path == null
      ? _prefs.remove(_avatarPathKey)
      : _prefs.setString(_avatarPathKey, path);
}
