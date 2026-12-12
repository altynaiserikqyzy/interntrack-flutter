import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:interntrack_flutter/core/domain/application_actions.dart';
import 'package:interntrack_flutter/core/domain/application_summary.dart';
import 'package:interntrack_flutter/core/domain/auth_actions.dart';
import 'package:interntrack_flutter/core/domain/catalogue_cache_actions.dart';
import 'package:interntrack_flutter/core/domain/internship_reference.dart';
import 'package:interntrack_flutter/features/profile/data/fake_profile_repository.dart';
import 'package:interntrack_flutter/features/profile/domain/settings_repository.dart';
import 'package:interntrack_flutter/features/profile/domain/theme_preference.dart';
import 'package:interntrack_flutter/features/profile/presentation/profile_notifier.dart';
import 'package:interntrack_flutter/features/profile/presentation/profile_screen.dart';

void main() {
  testWidgets('renders profile, switches theme mode and logs out', (
    tester,
  ) async {
    final settings = _MemorySettingsRepository();
    final profileNotifier = ProfileNotifier(
      profileRepository: FakeProfileRepository(),
      settingsRepository: settings,
    );
    await profileNotifier.load();
    final summary = _SummaryActions();
    final authActions = _TestAuthActions();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ProfileNotifier>.value(value: profileNotifier),
          ChangeNotifierProvider<_SummaryActions>.value(value: summary),
          ListenableProxyProvider<_SummaryActions, ApplicationActions>(
            update: (_, value, _) => value,
          ),
          Provider<CatalogueCacheActions>.value(
            value: _TestCatalogueCacheActions(),
          ),
          ListenableProvider<AuthActions>.value(value: authActions),
        ],
        child: const MaterialApp(home: Scaffold(body: ProfileScreen())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Altynai Rgalbekova'), findsOneWidget);
    expect(find.text('Java'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(profileNotifier.themeMode, ThemeMode.dark);

    await tester.ensureVisible(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Your saved session will be cleared.'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Log out'));
    await tester.pumpAndSettle();
    expect(authActions.logoutCount, 1);

    profileNotifier.dispose();
    summary.dispose();
    authActions.dispose();
  });
}

class _MemorySettingsRepository implements SettingsRepository {
  ThemePreference _mode = ThemePreference.system;

  @override
  Future<ThemePreference> loadThemeMode() async => _mode;

  @override
  Future<void> saveThemeMode(ThemePreference mode) async => _mode = mode;
}

class _SummaryActions extends ChangeNotifier implements ApplicationActions {
  @override
  int get activeApplicationsCount => 2;
  @override
  int get totalApplicationsCount => 3;
  @override
  ApplicationSummary applicationSummaryFor(InternshipReference internship) =>
      ApplicationSummary.fromApplications(
        internship: internship,
        applicationInternshipIds: const ['java-backend'],
      );
  @override
  bool get isSubmitting => false;
  @override
  bool hasApplied(String internshipId) => false;
  @override
  Future<Object?> apply({
    required InternshipReference internship,
    String? coverLetter,
  }) async => null;
}

class _TestAuthActions extends ChangeNotifier implements AuthActions {
  int logoutCount = 0;
  @override
  Future<void> logout() async {
    logoutCount++;
  }
}

class _TestCatalogueCacheActions implements CatalogueCacheActions {
  @override
  Future<void> clearCache() async {}
}
