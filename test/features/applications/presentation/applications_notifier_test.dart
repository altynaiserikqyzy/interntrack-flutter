import 'package:flutter_test/flutter_test.dart';
import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/features/applications/data/fake_applications_repository.dart';
import 'package:interntrack_flutter/features/applications/presentation/applications_notifier.dart';
import 'package:interntrack_flutter/features/catalogue/domain/internship.dart';

void main() {
  test('load fetches seeded applications', () async {
    final notifier = ApplicationsNotifier(
      repository: FakeApplicationsRepository(),
    );

    await notifier.load();

    expect(notifier.status, ApplicationsStatus.loaded);
    expect(notifier.items, hasLength(2));
    expect(notifier.items, isA<List>());
    final summary = notifier.applicationSummaryFor(
      _internship().copyWith(id: 'java-backend', title: 'Java Backend Intern'),
    );
    expect(summary.applicationCount, 1);
    expect(summary.title, 'Java Backend Intern');
    notifier.dispose();
  });

  test(
    'apply adds application and rejects duplicate with ApiException',
    () async {
      final notifier = ApplicationsNotifier(
        repository: FakeApplicationsRepository(),
      );
      await notifier.load();
      final internship = _internship();

      final created = await notifier.apply(
        internship: internship,
        coverLetter: ' Please consider my application. ',
      );
      expect(created.coverLetter, 'Please consider my application.');
      expect(notifier.items.first.id, created.id);
      expect(notifier.hasApplied(internship.id), isTrue);
      expect(notifier.isSubmitting, isFalse);

      await expectLater(
        notifier.apply(internship: internship),
        throwsA(
          isA<HttpStatusException>().having(
            (error) => error.statusCode,
            'statusCode',
            409,
          ),
        ),
      );
      expect(notifier.isSubmitting, isFalse);
      expect(notifier.error, isA<HttpStatusException>());
      notifier.dispose();
    },
  );
}

Internship _internship() => Internship(
  id: 'new-internship',
  title: 'Platform Engineering Intern',
  company: 'Northstar Tech',
  location: 'Almaty',
  format: InternshipFormat.hybrid,
  stipend: 'Paid',
  deadline: DateTime.utc(2027),
  description: 'Build platforms.',
  skills: const ['Dart'],
);
