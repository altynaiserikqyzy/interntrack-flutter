import 'package:flutter_test/flutter_test.dart';
import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/features/applications/domain/application_status.dart';
import 'package:interntrack_flutter/features/applications/domain/internship_application.dart';

void main() {
  test('parses application status aliases and serializes JSON', () {
    final application = InternshipApplication.fromJson({
      'id': 'a-1',
      'internshipId': 'java-backend',
      'internshipTitle': 'Java Backend Intern',
      'company': 'Northstar Tech',
      'status': 'underReview',
      'appliedAt': '2026-12-10T09:30:00.000Z',
      'coverLetter': 'Interested in backend systems.',
    });

    expect(application.status, ApplicationStatus.underReview);
    expect(application.status.label, 'Under review');
    expect(application.toJson()['status'], 'under_review');
    expect(
      application.toJson()['coverLetter'],
      'Interested in backend systems.',
    );
  });

  test('rejects invalid status and invalid appliedAt', () {
    final json = _applicationJson();
    expect(
      () => InternshipApplication.fromJson({...json, 'status': 'unknown'}),
      throwsA(isA<BadResponseException>()),
    );
    expect(
      () =>
          InternshipApplication.fromJson({...json, 'appliedAt': 'not-a-date'}),
      throwsA(isA<BadResponseException>()),
    );
  });
}

Map<String, dynamic> _applicationJson() => {
  'id': 'a-1',
  'internshipId': 'java-backend',
  'internshipTitle': 'Java Backend Intern',
  'company': 'Northstar Tech',
  'status': 'submitted',
  'appliedAt': '2026-12-10T09:30:00.000Z',
};
