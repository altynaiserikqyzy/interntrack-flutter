import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:interntrack_flutter/core/api/env.dart';
import 'package:interntrack_flutter/core/domain/application_actions.dart';
import 'package:interntrack_flutter/core/domain/auth_actions.dart';
import 'package:interntrack_flutter/core/domain/catalogue_cache_actions.dart';
import 'package:interntrack_flutter/core/network/api_client.dart';
import 'package:interntrack_flutter/features/catalogue/data/catalogue_file_cache.dart';
import 'package:interntrack_flutter/features/catalogue/data/fake_catalogue_repository.dart';
import 'package:interntrack_flutter/features/catalogue/data/remote_catalogue_repository.dart';
import 'package:interntrack_flutter/features/catalogue/domain/catalogue_repository.dart';
import 'package:interntrack_flutter/features/catalogue/presentation/catalogue_notifier.dart';
import 'package:interntrack_flutter/features/catalogue/presentation/catalogue_screen.dart';
import 'package:interntrack_flutter/features/applications/data/fake_applications_repository.dart';
import 'package:interntrack_flutter/features/applications/data/remote_applications_repository.dart';
import 'package:interntrack_flutter/features/applications/domain/applications_repository.dart';
import 'package:interntrack_flutter/features/applications/presentation/applications_notifier.dart';
import 'package:interntrack_flutter/features/applications/presentation/applications_screen.dart';
import 'package:interntrack_flutter/features/profile/data/fake_profile_repository.dart';
import 'package:interntrack_flutter/features/profile/data/local_settings_repository.dart';
import 'package:interntrack_flutter/features/profile/data/remote_profile_repository.dart';
import 'package:interntrack_flutter/features/profile/domain/profile_repository.dart';
import 'package:interntrack_flutter/features/profile/domain/settings_repository.dart';
import 'package:interntrack_flutter/features/profile/presentation/profile_notifier.dart';
import 'package:interntrack_flutter/features/profile/presentation/profile_screen.dart';

import 'core/storage/prefs_store.dart';
import 'core/storage/secure_store.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/fake_auth_repository.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/auth/presentation/auth_notifier.dart';
import 'features/auth/presentation/login_screen.dart';

void main() {
  runApp(const InternTrackApp());
}

class InternTrackApp extends StatelessWidget {
  const InternTrackApp({super.key, this.useFakes, this.applicationsRepository});

  final bool? useFakes;
  final ApplicationsRepository? applicationsRepository;

  @override
  Widget build(BuildContext context) => _buildApplication(context);

  Widget _buildApplication(BuildContext context) {
    final useFakeRepositories = useFakes ?? Env.useFakes;
    return MultiProvider(
      providers: [
        Provider<SecureStore>(create: (_) => SecureStore()),
        Provider<PrefsStore>(create: (_) => PrefsStore()),
        Provider<AuthRepository>(
          create: (context) =>
              FakeAuthRepository(secureStore: context.read<SecureStore>()),
        ),
        ChangeNotifierProvider<AuthNotifier>(
          create: (context) => AuthNotifier(
            repo: context.read<AuthRepository>(),
            clearCredentials: context.read<SecureStore>().deleteAuthToken,
          )..restore(),
        ),
        Provider<ApiClient>(
          create: (context) => ApiClient(
            baseUrl: Uri.parse(Env.apiBaseUrl),
            tokenProvider: context.read<SecureStore>().readAuthToken,
            onUnauthorized: () =>
                context.read<AuthNotifier>().handleUnauthorized(),
          ),
          dispose: (_, client) => client.close(),
        ),
        Provider<CatalogueFileCache>(create: (_) => CatalogueFileCache()),
        Provider<CatalogueRepository>(
          create: (context) => useFakeRepositories
              ? FakeCatalogueRepository()
              : RemoteCatalogueRepository(
                  apiClient: context.read<ApiClient>(),
                  cache: context.read<CatalogueFileCache>(),
                ),
        ),
        ChangeNotifierProvider<CatalogueNotifier>(
          create: (context) => CatalogueNotifier(
            repository: context.read<CatalogueRepository>(),
            cacheClearer: () => context.read<CatalogueFileCache>().clear(),
          )..load(),
        ),
        Provider<ApplicationsRepository>(
          create: (context) =>
              applicationsRepository ??
              (useFakeRepositories
                  ? FakeApplicationsRepository()
                  : RemoteApplicationsRepository(
                      apiClient: context.read<ApiClient>(),
                    )),
        ),
        ChangeNotifierProvider<ApplicationsNotifier>(
          create: (context) => ApplicationsNotifier(
            repository: context.read<ApplicationsRepository>(),
          )..load(),
        ),
        ListenableProxyProvider<ApplicationsNotifier, ApplicationActions>(
          update: (_, notifier, _) => notifier,
        ),
        ProxyProvider<CatalogueNotifier, CatalogueCacheActions>(
          update: (_, notifier, _) => notifier,
        ),
        ListenableProxyProvider<AuthNotifier, AuthActions>(
          update: (_, notifier, _) => notifier,
        ),
        Provider<SettingsRepository>(
          create: (context) =>
              LocalSettingsRepository(prefsStore: context.read<PrefsStore>()),
        ),
        Provider<ProfileRepository>(
          create: (context) => useFakeRepositories
              ? FakeProfileRepository()
              : RemoteProfileRepository(apiClient: context.read<ApiClient>()),
        ),
        ChangeNotifierProvider<ProfileNotifier>(
          create: (context) => ProfileNotifier(
            profileRepository: context.read<ProfileRepository>(),
            settingsRepository: context.read<SettingsRepository>(),
          )..load(),
        ),
      ],
      child: Builder(
        builder: (context) => MaterialApp(
          title: 'InternTrack',
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: context.watch<ProfileNotifier>().themeMode,
          home: const AuthGate(),
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => _buildGate(context);

  Widget _buildGate(BuildContext context) {
    final status = context.watch<AuthNotifier>().status;

    return switch (status) {
      AuthStatus.initial || AuthStatus.loading => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      AuthStatus.authenticated => const HomeScreen(),
      AuthStatus.unauthenticated || AuthStatus.error => const LoginScreen(),
    };
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) => _buildHome(context);

  Widget _buildHome(BuildContext context) {
    final session = context.watch<AuthNotifier>().session;
    final applicationCount = context
        .watch<ApplicationActions>()
        .totalApplicationsCount;
    final destinations = [
      const CatalogueScreen(),
      const ApplicationsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(switch (_selectedIndex) {
          0 => 'InternTrack',
          1 => 'Applications',
          _ => 'Profile',
        }),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => _confirmSignOut(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          if (session != null && _selectedIndex == 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Welcome, ${session.email}!'),
              ),
            ),
          Expanded(
            child: IndexedStack(index: _selectedIndex, children: destinations),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.work_outline),
            label: 'Catalogue',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: applicationCount > 0,
              label: Text('$applicationCount'),
              child: const Icon(Icons.assignment_outlined),
            ),
            label: 'Applications',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

Future<void> _confirmSignOut(BuildContext context) async {
  final shouldSignOut = await showDialog<bool>(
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
  if (shouldSignOut == true && context.mounted) {
    await context.read<AuthNotifier>().logout();
  }
}
