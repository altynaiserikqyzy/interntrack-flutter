import 'package:flutter/material.dart';
import 'package:interntrack_flutter/core/api/api_exception.dart';

import '../domain/profile_repository.dart';
import '../domain/settings_repository.dart';
import '../domain/student_profile.dart';
import '../domain/theme_preference.dart';

enum ProfileStatus { initial, loading, loaded, error }

class ProfileNotifier extends ChangeNotifier {
  ProfileNotifier({
    required this.profileRepository,
    required this.settingsRepository,
  });

  final ProfileRepository profileRepository;
  final SettingsRepository settingsRepository;

  ProfileStatus _status = ProfileStatus.initial;
  StudentProfile? _profile;
  ApiException? _error;
  bool _isSaving = false;
  ThemeMode _themeMode = ThemeMode.system;

  ProfileStatus get status => _status;
  StudentProfile? get profile => _profile;
  ApiException? get error => _error;
  bool get isSaving => _isSaving;
  ThemeMode get themeMode => _themeMode;

  Future<void> load() async {
    _status = ProfileStatus.loading;
    _error = null;
    notifyListeners();
    try {
      _themeMode = _toThemeMode(await settingsRepository.loadThemeMode());
    } catch (_) {
      _themeMode = ThemeMode.system;
    }

    try {
      _profile = await profileRepository.fetchProfile();
      _status = ProfileStatus.loaded;
    } on ApiException catch (error) {
      _error = error;
      _status = ProfileStatus.error;
    } catch (error) {
      _error = BadResponseException(message: 'Could not load profile: $error');
      _status = ProfileStatus.error;
    }
    notifyListeners();
  }

  Future<void> updateProfile(StudentProfile updated) async {
    _isSaving = true;
    _error = null;
    notifyListeners();
    try {
      _profile = await profileRepository.updateProfile(updated);
      _status = ProfileStatus.loaded;
    } on ApiException catch (error) {
      _error = error;
      rethrow;
    } catch (error) {
      final mappedError = BadResponseException(
        message: 'Could not save profile: $error',
      );
      _error = mappedError;
      throw mappedError;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    _error = null;
    notifyListeners();
    try {
      await settingsRepository.saveThemeMode(_toPreference(mode));
    } catch (error) {
      _error = BadResponseException(
        message: 'Could not save theme preference: $error',
      );
      notifyListeners();
    }
  }

  ThemeMode _toThemeMode(ThemePreference preference) => switch (preference) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };

  ThemePreference _toPreference(ThemeMode mode) => switch (mode) {
    ThemeMode.system => ThemePreference.system,
    ThemeMode.light => ThemePreference.light,
    ThemeMode.dark => ThemePreference.dark,
  };
}
