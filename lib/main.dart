import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
  const InternTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<SecureStore>(create: (_) => SecureStore()),
        Provider<PrefsStore>(create: (_) => PrefsStore()),
        Provider<AuthRepository>(
          create: (context) =>
              FakeAuthRepository(secureStore: context.read<SecureStore>()),
        ),
        ChangeNotifierProvider<AuthNotifier>(
          create: (context) =>
              AuthNotifier(repo: context.read<AuthRepository>())..restore(),
        ),
      ],
      child: MaterialApp(
        title: 'InternTrack',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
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

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AuthNotifier>().session;

    return Scaffold(
      appBar: AppBar(
        title: const Text('InternTrack'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => context.read<AuthNotifier>().logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Text(
          session == null
              ? 'Welcome to InternTrack!'
              : 'Welcome, ${session.email}!',
        ),
      ),
    );
  }
}
