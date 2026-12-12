import '../domain/catalogue_repository.dart';
import '../domain/catalogue_result.dart';
import '../domain/internship.dart';

class FakeCatalogueRepository implements CatalogueRepository {
  FakeCatalogueRepository({bool startFromCache = false})
    : _isFromCache = startFromCache;

  bool _isFromCache;
  final DateTime _cachedAt = DateTime.now();

  final List<Internship> _items = [
    Internship(
      id: 'java-backend',
      title: 'Java Backend Intern',
      company: 'Northstar Tech',
      location: 'Almaty, Kazakhstan',
      format: InternshipFormat.hybrid,
      stipend: '₸250,000 / month',
      deadline: DateTime.now().add(const Duration(days: 24)),
      description: 'Build backend services, write tests, and learn from an experienced engineering team.',
      skills: ['Java', 'Spring Boot', 'SQL', 'Git'],
    ),
    Internship(
      id: 'flutter-mobile',
      title: 'Flutter Mobile Developer Intern',
      company: 'BrightApps',
      location: 'Remote · Kazakhstan',
      format: InternshipFormat.remote,
      stipend: '₸200,000 / month',
      deadline: DateTime.now().add(const Duration(days: 18)),
      description:
          'Help ship cross-platform mobile features and improve app quality.',
      skills: ['Flutter', 'Dart', 'REST API', 'Git'],
    ),
    Internship(
      id: 'data-bi',
      title: 'Data & BI Intern',
      company: 'Steppe Analytics',
      location: 'Astana, Kazakhstan',
      format: InternshipFormat.onsite,
      stipend: '₸180,000 / month',
      deadline: DateTime.now().add(const Duration(days: 32)),
      description: 'Turn business questions into clear dashboards and useful data insights.',
      skills: ['SQL', 'Python', 'Power BI', 'Excel'],
    ),
    Internship(
      id: 'product-design',
      title: 'Product Design Intern',
      company: 'Qala',
      location: 'Remote',
      format: InternshipFormat.remote,
      stipend: 'Paid internship',
      deadline: DateTime.now().add(const Duration(days: 14)),
      description:
          'Support user research, prototyping, and design system improvements.',
      skills: ['Figma', 'Prototyping', 'Research'],
    ),
    Internship(
      id: 'qa-automation',
      title: 'QA Automation Intern',
      company: 'Orbit Labs',
      location: 'Almaty, Kazakhstan',
      format: InternshipFormat.hybrid,
      stipend: '₸220,000 / month',
      deadline: DateTime.now().add(const Duration(days: 28)),
      description: 'Create automated checks and help the team deliver reliable releases.',
      skills: ['Dart', 'Playwright', 'Testing', 'CI/CD'],
    ),
  ];

  @override
  Future<CatalogueResult> fetchInternships({
    bool forceRefresh = false,
    String query = '',
  }) async {
    if (forceRefresh) _isFromCache = false;
    return CatalogueResult(
      items: _items
          .where((internship) {
            final searchable = [
              internship.title,
              internship.company,
              ...internship.skills,
            ].join(' ').toLowerCase();
            return searchable.contains(query.trim().toLowerCase());
          })
          .toList(growable: false),
      isFromCache: _isFromCache,
      cachedAt: _cachedAt,
    );
  }

  @override
  Future<Internship> fetchInternshipById(String id) async =>
      _items.where((item) => item.id == id).first;
}
