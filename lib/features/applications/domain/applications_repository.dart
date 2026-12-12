import 'package:interntrack_flutter/core/domain/internship_reference.dart';

import 'internship_application.dart';

abstract interface class ApplicationsRepository {
  Future<List<InternshipApplication>> fetchApplications();

  Future<InternshipApplication> submitApplication({
    required InternshipReference internship,
    String? coverLetter,
  });
}
