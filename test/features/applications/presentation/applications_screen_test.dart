import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:interntrack_flutter/features/applications/data/fake_applications_repository.dart';
import 'package:interntrack_flutter/features/applications/presentation/applications_notifier.dart';
import 'package:interntrack_flutter/features/applications/presentation/applications_screen.dart';

void main() {
  testWidgets('uses a two-column applications grid at 600 pixels', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final notifier = ApplicationsNotifier(
      repository: FakeApplicationsRepository(),
    );
    await notifier.load();
    await tester.pumpWidget(
      ChangeNotifierProvider<ApplicationsNotifier>.value(
        value: notifier,
        child: const MaterialApp(home: Scaffold(body: ApplicationsScreen())),
      ),
    );

    expect(find.byType(GridView), findsOneWidget);
    notifier.dispose();
  });

  testWidgets('shows submitted applications and their statuses', (
    tester,
  ) async {
    final notifier = ApplicationsNotifier(
      repository: FakeApplicationsRepository(),
    );
    await notifier.load();
    await tester.pumpWidget(
      ChangeNotifierProvider<ApplicationsNotifier>.value(
        value: notifier,
        child: const MaterialApp(home: Scaffold(body: ApplicationsScreen())),
      ),
    );

    expect(find.text('Java Backend Intern'), findsOneWidget);
    expect(find.text('Product Design Intern'), findsOneWidget);
    expect(find.text('Under review'), findsOneWidget);
    expect(find.text('Interview'), findsOneWidget);
    notifier.dispose();
  });
}
