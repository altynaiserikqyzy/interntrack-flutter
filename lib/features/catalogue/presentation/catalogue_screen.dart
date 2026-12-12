import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/core/domain/application_actions.dart';
import 'package:interntrack_flutter/core/widgets/state_views.dart';

import '../domain/internship.dart';
import 'catalogue_notifier.dart';
import 'internship_detail_screen.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CatalogueNotifier>();
    if (notifier.status == CatalogueStatus.initial ||
        notifier.status == CatalogueStatus.loading) {
      return const LoadingView(message: 'Loading internships…');
    }
    if (notifier.status == CatalogueStatus.error) {
      return ErrorView(
        exception:
            notifier.error ??
            const BadResponseException(message: 'Could not load internships.'),
        onRetry: notifier.load,
      );
    }

    return _buildLoadedContent(context, notifier);
  }

  Widget _buildLoadedContent(BuildContext context, CatalogueNotifier notifier) {
    final items = notifier.visibleItems;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;
        return RefreshIndicator(
          onRefresh: notifier.refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    if (notifier.isFromCache) _staleBanner(context),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextField(
                        controller: _searchController,
                        onChanged: notifier.updateQuery,
                        decoration: InputDecoration(
                          hintText: 'Search internships',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear search',
                                  onPressed: () {
                                    _searchController.clear();
                                    notifier.updateQuery('');
                                  },
                                  icon: const Icon(Icons.clear),
                                ),
                        ),
                      ),
                    ),
                    _buildFilters(context, notifier),
                  ]),
                ),
              ),
              if (items.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: EmptyView(
                      message: 'No internships match your search.',
                    ),
                  ),
                )
              else if (isWide)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 520,
                          mainAxisExtent: 320,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 0,
                        ),
                    itemCount: items.length,
                    itemBuilder: (context, index) =>
                        _buildInternshipCard(context, items[index]),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) =>
                        _buildInternshipCard(context, items[index]),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _staleBanner(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.tertiaryContainer,
    borderRadius: BorderRadius.circular(12),
    child: const Padding(
      padding: EdgeInsets.all(12),
      child: Row(
        children: [
          Icon(Icons.cloud_off_outlined),
          SizedBox(width: 8),
          Expanded(child: Text('Показаны сохранённые данные · нет соединения')),
        ],
      ),
    ),
  );

  Widget _buildInternshipCard(BuildContext context, Internship item) =>
      _InternshipCard(
        internship: item,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => InternshipDetailScreen(internship: item),
          ),
        ),
      );

  Widget _buildFilters(BuildContext context, CatalogueNotifier notifier) {
    const labels = <CatalogueFormatFilter, String>{
      CatalogueFormatFilter.all: 'All',
      CatalogueFormatFilter.remote: 'Remote',
      CatalogueFormatFilter.hybrid: 'Hybrid',
      CatalogueFormatFilter.onsite: 'Onsite',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        spacing: 8,
        children: labels.entries
            .map(
              (entry) => ChoiceChip(
                label: Text(entry.value),
                selected: notifier.formatFilter == entry.key,
                onSelected: (_) => notifier.setFormatFilter(entry.key),
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}

class _InternshipCard extends StatelessWidget {
  const _InternshipCard({required this.internship, required this.onTap});

  final Internship internship;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final applicationSummary = context
        .watch<ApplicationActions?>()
        ?.applicationSummaryFor(internship);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(internship.title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(internship.company, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  _InfoLabel(
                    icon: Icons.location_on_outlined,
                    text: internship.location,
                  ),
                  _InfoLabel(
                    icon: Icons.work_outline,
                    text: internship.format.name,
                  ),
                  _InfoLabel(
                    icon: Icons.payments_outlined,
                    text: internship.stipend,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Skills: ${internship.skills.join(' · ')}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                'Deadline: ${_formatDate(internship.deadline)}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Your applications: ${applicationSummary?.applicationCount ?? 0}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}.${value.month.toString().padLeft(2, '0')}.${value.year}';
}

class _InfoLabel extends StatelessWidget {
  const _InfoLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(icon, size: 16), const SizedBox(width: 4), Text(text)],
  );
}
