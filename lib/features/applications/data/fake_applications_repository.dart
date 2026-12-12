import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/core/domain/internship_reference.dart';

import '../domain/application_status.dart';
import '../domain/applications_repository.dart';
import '../domain/internship_application.dart';

class FakeApplicationsRepository implements ApplicationsRepository {
  FakeApplicationsRepository({bool seedDemoApplications = true})
    : _items = seedDemoApplications
          ? _demoApplications()
          : <InternshipApplication>[];

  static List<InternshipApplication> _demoApplications() => [
    InternshipApplication(
      id: 'application-java-backend',
      internshipId: 'java-backend',
      internshipTitle: 'Java Backend Intern',
      company: 'Northstar Tech',
      status: ApplicationStatus.underReview,
      appliedAt: DateTime.now().subtract(const Duration(days: 5)),
      coverLetter: 'I am excited to contribute to reliable backend services.',
    ),
    InternshipApplication(
      id: 'application-product-design',
      internshipId: 'product-design',
      internshipTitle: 'Product Design Intern',
      company: 'Qala',
      status: ApplicationStatus.interview,
      appliedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  final List<InternshipApplication> _items;
  int _nextId = 1;

  @override
  Future<List<InternshipApplication>> fetchApplications() async =>
      List.unmodifiable(_items);

  @override
  Future<InternshipApplication> submitApplication({
    required InternshipReference internship,
    String? coverLetter,
  }) async {
    if (_items.any((item) => item.internshipId == internship.id)) {
      throw const HttpStatusException(statusCode: 409, body: 'Already applied');
    }

    final normalizedCoverLetter = coverLetter?.trim();
    final application = InternshipApplication(
      id: 'application-${_nextId++}',
      internshipId: internship.id,
      internshipTitle: internship.title,
      company: internship.company,
      status: ApplicationStatus.submitted,
      appliedAt: DateTime.now(),
      coverLetter:
          normalizedCoverLetter == null || normalizedCoverLetter.isEmpty
          ? null
          : normalizedCoverLetter,
    );
    _items.insert(0, application);
    return application;
  }
}
