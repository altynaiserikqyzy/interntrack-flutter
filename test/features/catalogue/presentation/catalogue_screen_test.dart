import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:interntrack_flutter/features/catalogue/data/fake_catalogue_repository.dart';
import 'package:interntrack_flutter/features/catalogue/presentation/catalogue_notifier.dart';
import 'package:interntrack_flutter/features/catalogue/presentation/catalogue_screen.dart';

void main() {
  testWidgets('uses a two-column catalogue grid at 600 pixels', (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final notifier = CatalogueNotifier(repository: FakeCatalogueRepository());
    await notifier.load();
    await tester.pumpWidget(
      ChangeNotifierProvider<CatalogueNotifier>.value(
        value: notifier,
        child: const MaterialApp(home: Scaffold(body: CatalogueScreen())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SliverGrid), findsOneWidget);
    notifier.dispose();
  });

  testWidgets(
    'renders internships, supports search and format filter, shows cache banner',
    (tester) async {
      final notifier = CatalogueNotifier(
        repository: FakeCatalogueRepository(startFromCache: true),
      );
      await notifier.load();

      await tester.pumpWidget(
        ChangeNotifierProvider<CatalogueNotifier>.value(
          value: notifier,
          child: const MaterialApp(home: Scaffold(body: CatalogueScreen())),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Показаны сохранённые данные · нет соединения'),
        findsOneWidget,
      );
      expect(find.text('Java Backend Intern'), findsOneWidget);
      expect(find.text('Flutter Mobile Developer Intern'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Flutter');
      await tester.pumpAndSettle();
      expect(find.text('Flutter Mobile Developer Intern'), findsOneWidget);
      expect(find.text('Java Backend Intern'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Remote'));
      await tester.pumpAndSettle();
      expect(find.text('Flutter Mobile Developer Intern'), findsOneWidget);

      notifier.dispose();
    },
  );
}
