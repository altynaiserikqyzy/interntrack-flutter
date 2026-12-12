import 'package:flutter/foundation.dart' show Listenable;

import 'application_summary.dart';
import 'internship_reference.dart';

abstract interface class ApplicationActions implements Listenable {
  bool get isSubmitting;
  int get totalApplicationsCount;
  int get activeApplicationsCount;
  ApplicationSummary applicationSummaryFor(InternshipReference internship);
  bool hasApplied(String internshipId);
  Future<Object?> apply({
    required InternshipReference internship,
    String? coverLetter,
  });
}
