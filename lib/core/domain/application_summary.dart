import 'internship_reference.dart';

/// A catalogue listing enriched with the number of matching applications.
class ApplicationSummary {
  ApplicationSummary._({
    required this.internshipId,
    required this.title,
    required this.company,
    required this.applicationCount,
  });

  factory ApplicationSummary.fromApplications({
    required InternshipReference internship,
    required Iterable<String> applicationInternshipIds,
  }) => ApplicationSummary._(
    internshipId: internship.id,
    title: internship.title,
    company: internship.company,
    applicationCount: applicationInternshipIds
        .where((id) => id == internship.id)
        .length,
  );

  final String internshipId;
  final String title;
  final String company;
  final int applicationCount;
}
