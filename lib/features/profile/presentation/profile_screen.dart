import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/core/domain/application_actions.dart';
import 'package:interntrack_flutter/core/domain/auth_actions.dart';
import 'package:interntrack_flutter/core/domain/catalogue_cache_actions.dart';
import 'package:interntrack_flutter/core/widgets/state_views.dart';

import '../domain/student_profile.dart';
import 'about_screen.dart';
import 'profile_notifier.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<ProfileNotifier>();
    return switch (notifier.status) {
      ProfileStatus.initial ||
      ProfileStatus.loading => const LoadingView(message: 'Loading profile…'),
      ProfileStatus.error => ErrorView(
        exception:
            notifier.error ??
            const BadResponseException(message: 'Could not load profile.'),
        onRetry: notifier.load,
      ),
      ProfileStatus.loaded when notifier.profile == null => const EmptyView(
        message: 'Profile information is unavailable.',
      ),
      ProfileStatus.loaded => _profileContent(context, notifier),
    };
  }

  Widget _profileContent(BuildContext context, ProfileNotifier notifier) {
    final profile = notifier.profile;
    if (profile == null) {
      return const EmptyView(message: 'Profile information is unavailable.');
    }
    final applicationActions = context.watch<ApplicationActions>();
    return RefreshIndicator(
      onRefresh: notifier.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        child: Text(_initials(profile.fullName)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.fullName,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(profile.email),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _ProfileLine(
                    icon: Icons.school_outlined,
                    text: profile.university,
                  ),
                  _ProfileLine(
                    icon: Icons.menu_book_outlined,
                    text: profile.major,
                  ),
                  _ProfileLine(
                    icon: Icons.event_outlined,
                    text: 'Graduation ${profile.graduationYear}',
                  ),
                  if (profile.githubUrl case final githubUrl?)
                    _ProfileLine(icon: Icons.code, text: githubUrl),
                  if (profile.resumeUrl case final resumeUrl?)
                    _ProfileLine(
                      icon: Icons.description_outlined,
                      text: resumeUrl,
                    ),
                  const SizedBox(height: 12),
                  Text(
                    'Skills',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: profile.skills
                        .map((skill) => Chip(label: Text(skill)))
                        .toList(growable: false),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: notifier.isSaving
                          ? null
                          : () => _editProfile(context, notifier, profile),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit profile'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Applications',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _StatValue(
                          value: applicationActions.totalApplicationsCount,
                          label: 'Total',
                        ),
                      ),
                      Expanded(
                        child: _StatValue(
                          value: applicationActions.activeApplicationsCount,
                          label: 'Active / interview',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Settings',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Appearance',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: Text('System'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                        ),
                      ],
                      selected: {notifier.themeMode},
                      onSelectionChanged: (selection) =>
                          notifier.setThemeMode(selection.first),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.info_outline),
                    title: const Text('About InternTrack'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AboutScreen(),
                      ),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.delete_sweep_outlined),
                    title: const Text('Clear offline cache'),
                    onTap: () => _clearCache(context),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      onPressed: () => _confirmLogout(context),
                      icon: const Icon(Icons.logout),
                      label: const Text('Log out'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editProfile(
    BuildContext context,
    ProfileNotifier notifier,
    StudentProfile profile,
  ) async {
    final updated = await showModalBottomSheet<StudentProfile>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ProfileEditSheet(profile: profile),
    );
    if (updated == null || !context.mounted) return;
    try {
      await notifier.updateProfile(updated);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profile updated.')));
    } on Exception catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiException ? error.message : 'Could not update profile.',
          ),
        ),
      );
    }
  }

  Future<void> _clearCache(BuildContext context) async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear offline cache?'),
        content: const Text(
          'The next catalogue visit will need an internet connection.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear cache'),
          ),
        ],
      ),
    );
    if (shouldClear != true || !context.mounted) return;
    try {
      await context.read<CatalogueCacheActions>().clearCache();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Offline catalogue cache cleared.')),
      );
    } on Exception catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not clear cache: $error')));
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Your saved session will be cleared.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (shouldLogout == true && context.mounted) {
      await context.read<AuthActions>().logout();
    }
  }

  String _initials(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty);
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }
}

class _ProfileLine extends StatelessWidget {
  const _ProfileLine({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _StatValue extends StatelessWidget {
  const _StatValue({required this.value, required this.label});
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Semantics(
        label: '$label: $value',
        child: Text(
          '$value',
          key: ValueKey<String>('profile-stat-$label'),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
      Text(label, textAlign: TextAlign.center),
    ],
  );
}

class _ProfileEditSheet extends StatefulWidget {
  const _ProfileEditSheet({required this.profile});
  final StudentProfile profile;

  @override
  State<_ProfileEditSheet> createState() => _ProfileEditSheetState();
}

class _ProfileEditSheetState extends State<_ProfileEditSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _universityController;
  late final TextEditingController _majorController;
  late final TextEditingController _skillsController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.fullName);
    _universityController = TextEditingController(
      text: widget.profile.university,
    );
    _majorController = TextEditingController(text: widget.profile.major);
    _skillsController = TextEditingController(
      text: widget.profile.skills.join(', '),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _universityController.dispose();
    _majorController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    final university = _universityController.text.trim();
    final major = _majorController.text.trim();
    if (name.isEmpty || university.isEmpty || major.isEmpty) return;
    Navigator.of(context).pop(
      widget.profile.copyWith(
        fullName: name,
        university: university,
        major: major,
        skills: _skillsController.text
            .split(',')
            .map((skill) => skill.trim())
            .where((skill) => skill.isNotEmpty)
            .toList(growable: false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      20,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Edit profile', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Full name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _universityController,
            decoration: const InputDecoration(labelText: 'University'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _majorController,
            decoration: const InputDecoration(labelText: 'Major'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _skillsController,
            decoration: const InputDecoration(
              labelText: 'Skills (comma separated)',
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _save, child: const Text('Save changes')),
        ],
      ),
    ),
  );
}
