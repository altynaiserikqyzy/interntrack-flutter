import 'package:interntrack_flutter/core/api/api_exception.dart';

import 'application_status.dart';

class InternshipApplication {
  const InternshipApplication({
    required this.id,
    required this.internshipId,
    required this.internshipTitle,
    required this.company,
    required this.status,
    required this.appliedAt,
    this.coverLetter,
  });

  final String id;
  final String internshipId;
  final String internshipTitle;
  final String company;
  final ApplicationStatus status;
  final DateTime appliedAt;
  final String? coverLetter;

  factory InternshipApplication.fromJson(Map<String, dynamic> json) {
    final appliedAtText = json.requireString('appliedAt');
    final appliedAt = DateTime.tryParse(appliedAtText);
    if (appliedAt == null) {
      throw BadResponseException.field(
        'appliedAt',
        expected: 'ISO-8601 date',
        actual: appliedAtText,
      );
    }

    return InternshipApplication(
      id: json.requireString('id'),
      internshipId: json.requireString('internshipId'),
      internshipTitle: json.requireString('internshipTitle'),
      company: json.requireString('company'),
      status: ApplicationStatus.fromJson(json.requireString('status')),
      appliedAt: appliedAt,
      coverLetter: json.optionalString('coverLetter'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'internshipId': internshipId,
    'internshipTitle': internshipTitle,
    'company': company,
    'status': status.toJson(),
    'appliedAt': appliedAt.toIso8601String(),
    if (coverLetter != null) 'coverLetter': coverLetter,
  };
}
