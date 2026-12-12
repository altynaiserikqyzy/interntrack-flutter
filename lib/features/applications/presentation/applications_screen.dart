import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:interntrack_flutter/core/widgets/state_views.dart';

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
        exception: notifier.error!,
        onRetry: notifier.load,
      ),
      ApplicationsStatus.loaded when notifier.items.isEmpty => const EmptyView(
        message: 'You have not applied to any internships yet.',
      ),
      ApplicationsStatus.loaded => RefreshIndicator(
        onRefresh: notifier.load,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: notifier.items.length,
          itemBuilder: (context, index) {
            final application = notifier.items[index];
            return Card(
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
                    Text('Applied: ${_formatDate(application.appliedAt)}'),
                    if (application.coverLetter case final coverLetter?) ...[
                      const SizedBox(height: 8),
                      Text(
                        coverLetter,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    };
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
}
