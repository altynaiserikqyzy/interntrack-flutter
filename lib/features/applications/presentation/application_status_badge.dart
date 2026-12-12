import 'package:flutter/material.dart';

import '../domain/application_status.dart';

class ApplicationStatusBadge extends StatelessWidget {
  const ApplicationStatusBadge({super.key, required this.status});

  final ApplicationStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = switch (status) {
      ApplicationStatus.submitted => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      ApplicationStatus.underReview => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      ApplicationStatus.interview => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      ApplicationStatus.accepted => (
        Colors.green.shade100,
        Colors.green.shade900,
      ),
      ApplicationStatus.rejected => (
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
    };
    return Chip(
      label: Text(status.label),
      backgroundColor: background,
      labelStyle: TextStyle(color: foreground),
      visualDensity: VisualDensity.compact,
      side: BorderSide.none,
    );
  }
}
