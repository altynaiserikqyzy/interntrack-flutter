import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:interntrack_flutter/core/storage/prefs_store.dart';
import 'package:interntrack_flutter/features/profile/data/local_settings_repository.dart';
import 'package:interntrack_flutter/features/profile/domain/theme_preference.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('persists and restores theme mode', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final repository = LocalSettingsRepository(prefsStore: PrefsStore());

    expect(await repository.loadThemeMode(), ThemePreference.system);
    await repository.saveThemeMode(ThemePreference.dark);
    expect(await repository.loadThemeMode(), ThemePreference.dark);
  });
}
