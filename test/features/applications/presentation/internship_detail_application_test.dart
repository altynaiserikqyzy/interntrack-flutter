import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:interntrack_flutter/core/domain/application_actions.dart';
import 'package:interntrack_flutter/features/applications/data/fake_applications_repository.dart';
import 'package:interntrack_flutter/features/applications/presentation/applications_notifier.dart';
import 'package:interntrack_flutter/features/catalogue/domain/internship.dart';
import 'package:interntrack_flutter/features/catalogue/presentation/internship_detail_screen.dart';

void main() {
  testWidgets('submits application from internship details', (tester) async {
    final notifier = ApplicationsNotifier(
      repository: FakeApplicationsRepository(),
    );
    await notifier.load();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ApplicationsNotifier>.value(value: notifier),
          ListenableProxyProvider<ApplicationsNotifier, ApplicationActions>(
            update: (_, value, _) => value,
          ),
        ],
        child: MaterialApp(
          home: InternshipDetailScreen(internship: _internship()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Apply now'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Apply now'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'I am excited about this role.',
    );
    await tester.tap(find.text('Submit application'));
    await tester.pumpAndSettle();

    expect(notifier.hasApplied('internship-to-apply'), isTrue);
    expect(find.text('Already applied'), findsOneWidget);
    expect(find.text('Application submitted successfully.'), findsOneWidget);
    notifier.dispose();
  });
}

Internship _internship() => Internship(
  id: 'internship-to-apply',
  title: 'QA Automation Intern',
  company: 'Orbit Labs',
  location: 'Almaty',
  format: InternshipFormat.hybrid,
  stipend: 'Paid',
  deadline: DateTime.utc(2027),
  description: 'Automate tests.',
  skills: const ['Dart', 'Testing'],
);
