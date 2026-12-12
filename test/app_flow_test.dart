import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/core/network/api_client.dart';
import 'package:interntrack_flutter/features/applications/data/fake_applications_repository.dart';
import 'package:interntrack_flutter/features/applications/presentation/applications_screen.dart';
import 'package:interntrack_flutter/features/auth/presentation/auth_notifier.dart';
import 'package:interntrack_flutter/features/auth/presentation/login_screen.dart';
import 'package:interntrack_flutter/features/catalogue/presentation/catalogue_screen.dart';
import 'package:interntrack_flutter/features/catalogue/presentation/internship_detail_screen.dart';
import 'package:interntrack_flutter/features/profile/presentation/profile_screen.dart';
import 'package:interntrack_flutter/features/profile/presentation/profile_notifier.dart';

import 'package:interntrack_flutter/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'student completes auth, catalogue, application and profile flow',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      final applications = FakeApplicationsRepository(
        seedDemoApplications: false,
      );

      await tester.pumpWidget(
        InternTrackApp(useFakes: true, applicationsRepository: applications),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'student@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'secure-pass');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();

      expect(find.byType(CatalogueScreen), findsOneWidget);
      expect(find.text('Welcome, student@example.com!'), findsOneWidget);
      expect(find.text('Flutter Mobile Developer Intern'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Flutter');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Remote'));
      await tester.pumpAndSettle();
      expect(find.text('Flutter Mobile Developer Intern'), findsOneWidget);
      expect(find.text('Java Backend Intern'), findsNothing);

      await tester.tap(find.text('Flutter Mobile Developer Intern'));
      await tester.pumpAndSettle();
      expect(find.byType(InternshipDetailScreen), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Apply now'), 250);
      await tester.tap(find.text('Apply now'));
      await tester.pumpAndSettle();
      final coverLetterField = find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Cover letter (optional)',
      );
      await tester.enterText(
        coverLetterField,
        'I would love to build mobile apps.',
      );
      await tester.tap(find.text('Submit application'));
      await tester.pumpAndSettle();
      expect(find.text('Already applied'), findsOneWidget);
      expect(find.text('Application submitted successfully.'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        'Flutter',
      );
      expect(find.text('Your applications: 1'), findsOneWidget);
      await tester.tap(find.text('Applications').last);
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationsScreen), findsOneWidget);
      expect(find.text('Flutter Mobile Developer Intern'), findsOneWidget);
      expect(find.text('Submitted'), findsOneWidget);
      expect(find.text('I would love to build mobile apps.'), findsOneWidget);

      await tester.tap(find.text('Profile').last);
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('Altynai Rgalbekova'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('profile-stat-Total')),
        findsOneWidget,
      );
      expect(find.text('1', skipOffstage: false), findsNWidgets(3));
      expect(
        find.byKey(const ValueKey<String>('profile-stat-Active / interview')),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('Edit profile'));
      await tester.tap(find.text('Edit profile'));
      await tester.pumpAndSettle();
      final skillsField = find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Skills (comma separated)',
      );
      await tester.enterText(
        skillsField,
        'Java, Spring Boot, Flutter, Dart, SQL, Docker',
      );
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      expect(find.text('Docker'), findsOneWidget);

      await tester.ensureVisible(find.text('Dark'));
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      final profileNotifier = Provider.of<ProfileNotifier>(
        tester.element(find.byType(ProfileScreen)),
        listen: false,
      );
      expect(profileNotifier.themeMode, ThemeMode.dark);
      final materialApp = tester.widget<MaterialApp>(
        find.byType(MaterialApp).first,
      );
      expect(materialApp.themeMode, ThemeMode.dark);

      await tester.ensureVisible(find.text('Log out'));
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      expect(find.text('Your saved session will be cleared.'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Log out'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(CatalogueScreen), findsNothing);
    },
  );

  test(
    '401 notification signs out and clears credentials without escaping',
    () async {
      var clearedCredentials = false;
      final authNotifier = AuthNotifier(
        clearCredentials: () async {
          clearedCredentials = true;
        },
      );
      final apiClient = ApiClient(
        baseUrl: Uri.parse('https://example.test/'),
        client: MockClient((_) async => http.Response('', 401)),
        onUnauthorized: authNotifier.handleUnauthorized,
      );

      await expectLater(
        apiClient.getJson('/protected'),
        throwsA(isA<UnauthorizedException>()),
      );
      await Future<void>.delayed(Duration.zero);

      expect(authNotifier.status, AuthStatus.unauthenticated);
      expect(clearedCredentials, isTrue);
      apiClient.close();
      authNotifier.dispose();
    },
  );
}
