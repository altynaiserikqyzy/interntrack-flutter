import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:interntrack_flutter/core/domain/application_actions.dart';

import '../domain/internship.dart';
import 'application_form_sheet.dart';

class InternshipDetailScreen extends StatelessWidget {
  const InternshipDetailScreen({super.key, required this.internship});

  final Internship internship;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final applications = context.watch<ApplicationActions>();
    final hasApplied = applications.hasApplied(internship.id);
    return Scaffold(
      appBar: AppBar(title: const Text('Internship details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(internship.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(internship.company, style: theme.textTheme.titleMedium),
          const SizedBox(height: 20),
          _DetailRow(label: 'Location', value: internship.location),
          _DetailRow(label: 'Format', value: internship.format.name),
          _DetailRow(label: 'Stipend', value: internship.stipend),
          _DetailRow(
            label: 'Deadline',
            value:
                '${internship.deadline.day.toString().padLeft(2, '0')}.${internship.deadline.month.toString().padLeft(2, '0')}.${internship.deadline.year}',
          ),
          const SizedBox(height: 24),
          Text('About the role', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(internship.description),
          const SizedBox(height: 24),
          Text('Requirements and skills', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          ...internship.skills.map(
            (skill) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.check_circle_outline),
              title: Text(skill),
            ),
          ),
          const SizedBox(height: 20),
          if (hasApplied)
            const FilledButton(onPressed: null, child: Text('Already applied'))
          else
            FilledButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (_) => ApplicationFormSheet(internship: internship),
              ),
              child: const Text('Apply now'),
            ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        SizedBox(width: 92, child: Text(label)),
        Expanded(child: Text(value)),
      ],
    ),
  );
}
