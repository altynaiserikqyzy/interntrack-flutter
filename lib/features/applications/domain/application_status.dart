import 'package:interntrack_flutter/core/api/api_exception.dart';

enum ApplicationStatus {
  submitted('Submitted', 'submitted'),
  underReview('Under review', 'under_review'),
  interview('Interview', 'interview'),
  accepted('Accepted', 'accepted'),
  rejected('Rejected', 'rejected');

  const ApplicationStatus(this.label, this.jsonValue);

  final String label;
  final String jsonValue;

  static ApplicationStatus fromJson(String value) {
    final normalized = value.trim().toLowerCase().replaceAll('-', '_');
    return switch (normalized) {
      'submitted' => ApplicationStatus.submitted,
      'under_review' || 'underreview' => ApplicationStatus.underReview,
      'interview' => ApplicationStatus.interview,
      'accepted' => ApplicationStatus.accepted,
      'rejected' => ApplicationStatus.rejected,
      _ => throw BadResponseException.field(
        'status',
        expected: 'submitted, under_review, interview, accepted, or rejected',
        actual: value,
      ),
    };
  }

  String toJson() => jsonValue;
}
