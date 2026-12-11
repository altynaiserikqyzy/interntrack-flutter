import 'package:flutter/material.dart';

import '../domain/internship.dart';

class InternshipDetailScreen extends StatelessWidget {
  const InternshipDetailScreen({super.key, required this.internship});

  final Internship internship;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                '${internship.deadline.day}.${internship.deadline.month}.${internship.deadline.year}',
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
