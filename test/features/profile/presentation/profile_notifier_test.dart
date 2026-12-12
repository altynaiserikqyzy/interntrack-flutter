import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interntrack_flutter/features/profile/data/fake_profile_repository.dart';
import 'package:interntrack_flutter/features/profile/domain/settings_repository.dart';
import 'package:interntrack_flutter/features/profile/domain/theme_preference.dart';
import 'package:interntrack_flutter/features/profile/presentation/profile_notifier.dart';

void main() {
  test('load retrieves profile and saved theme mode', () async {
    final settings = _MemorySettingsRepository()..mode = ThemePreference.dark;
    final notifier = ProfileNotifier(
      profileRepository: FakeProfileRepository(),
      settingsRepository: settings,
    );

    await notifier.load();

    expect(notifier.status, ProfileStatus.loaded);
    expect(notifier.profile!.university, contains('Almaty'));
    expect(notifier.themeMode, ThemeMode.dark);
    notifier.dispose();
  });

  test('updateProfile saves the new profile', () async {
    final repository = FakeProfileRepository();
    final notifier = ProfileNotifier(
      profileRepository: repository,
      settingsRepository: _MemorySettingsRepository(),
    );
    await notifier.load();
    final updated = notifier.profile!.copyWith(fullName: 'Updated Student');

    await notifier.updateProfile(updated);

    expect(notifier.profile!.fullName, 'Updated Student');
    expect(notifier.isSaving, isFalse);
    expect((await repository.fetchProfile()).fullName, 'Updated Student');
    notifier.dispose();
  });

  test('setThemeMode changes and persists the preference', () async {
    final settings = _MemorySettingsRepository();
    final notifier = ProfileNotifier(
      profileRepository: FakeProfileRepository(),
      settingsRepository: settings,
    );

    await notifier.setThemeMode(ThemeMode.light);

    expect(notifier.themeMode, ThemeMode.light);
    expect(settings.mode, ThemePreference.light);
    notifier.dispose();
  });
}

class _MemorySettingsRepository implements SettingsRepository {
  ThemePreference mode = ThemePreference.system;

  @override
  Future<ThemePreference> loadThemeMode() async => mode;

  @override
  Future<void> saveThemeMode(ThemePreference mode) async {
    this.mode = mode;
  }
}
