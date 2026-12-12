import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interntrack_flutter/core/api/env.dart';
import 'package:interntrack_flutter/features/profile/presentation/about_screen.dart';

void main() {
  testWidgets('shows version, mode, environment, and configured API host', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));

    expect(find.text('InternTrack'), findsOneWidget);
    expect(find.text('Version ${Env.appVersion}'), findsOneWidget);
    expect(
      find.text(Env.useFakes ? 'Demo (USE_FAKES=true)' : 'Live API'),
      findsOneWidget,
    );
    expect(
      find.text(Env.name == 'dev' ? 'development' : 'production'),
      findsOneWidget,
    );
    expect(find.text(Uri.parse(Env.apiBaseUrl).host), findsOneWidget);
  });
}
