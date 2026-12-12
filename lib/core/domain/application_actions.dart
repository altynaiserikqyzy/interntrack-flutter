import 'package:flutter/foundation.dart' show Listenable;

import 'internship_reference.dart';

abstract interface class ApplicationActions implements Listenable {
  bool get isSubmitting;
  int get totalApplicationsCount;
  int get activeApplicationsCount;
  bool hasApplied(String internshipId);
  Future<Object?> apply({
    required InternshipReference internship,
    String? coverLetter,
  });
}
