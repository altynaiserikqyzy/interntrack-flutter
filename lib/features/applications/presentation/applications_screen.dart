import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/core/widgets/state_views.dart';

import '../domain/internship_application.dart';
import 'application_status_badge.dart';
import 'applications_notifier.dart';

class ApplicationsScreen extends StatelessWidget {
  const ApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<ApplicationsNotifier>();
    return switch (notifier.status) {
      ApplicationsStatus.initial || ApplicationsStatus.loading =>
        const LoadingView(message: 'Loading applications…'),
      ApplicationsStatus.error => ErrorView(
        exception:
            notifier.error ??
            const BadResponseException(message: 'Could not load applications.'),
        onRetry: notifier.load,
      ),
      ApplicationsStatus.loaded when notifier.items.isEmpty => const EmptyView(
        message: 'You have not applied to any internships yet.',
      ),
      ApplicationsStatus.loaded => LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 600;
          return RefreshIndicator(
            onRefresh: notifier.load,
            child: isWide
                ? GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 520,
                          mainAxisExtent: 240,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 0,
                        ),
                    itemCount: notifier.items.length,
                    itemBuilder: (context, index) =>
                        _ApplicationCard(application: notifier.items[index]),
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: notifier.items.length,
                    itemBuilder: (context, index) =>
                        _ApplicationCard(application: notifier.items[index]),
                  ),
          );
        },
      ),
    };
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({required this.application});

  final InternshipApplication application;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application.internshipTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(application.company),
                  ],
                ),
              ),
              ApplicationStatusBadge(status: application.status),
            ],
          ),
          const SizedBox(height: 8),
          Text('Applied: ${_ApplicationsDate.format(application.appliedAt)}'),
          if (application.coverLetter case final String coverLetter) ...[
            const SizedBox(height: 8),
            Text(coverLetter, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ],
      ),
    ),
  );
}

abstract final class _ApplicationsDate {
  static String format(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
}
