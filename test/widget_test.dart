import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:interntrack_flutter/main.dart';

void main() {
  testWidgets('InternTrack signs in and shows HomeScreen', (
    WidgetTester tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    await tester.pumpWidget(const InternTrackApp(useFakes: true));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to InternTrack'), findsOneWidget);
    expect(find.text('Sign in'), findsNWidgets(2));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'altynai@example.com');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('InternTrack'), findsOneWidget);
    expect(find.text('Welcome, altynai@example.com!'), findsOneWidget);
  });
}
