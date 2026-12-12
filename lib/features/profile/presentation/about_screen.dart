import 'package:flutter/material.dart';
import 'package:interntrack_flutter/core/api/env.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  String get _environment => switch (Env.name.toLowerCase()) {
    'dev' || 'development' => 'development',
    _ => 'production',
  };

  String get _apiHost {
    final uri = Uri.tryParse(Env.apiBaseUrl);
    final host = uri?.host;
    return host == null || host.isEmpty ? 'Not configured' : host;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About InternTrack')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 20),
        const CircleAvatar(
          radius: 42,
          child: Icon(Icons.work_outline, size: 42),
        ),
        const SizedBox(height: 16),
        Text(
          'InternTrack',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text('Version ${Env.appVersion}', textAlign: TextAlign.center),
        const SizedBox(height: 32),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.tune),
                title: const Text('Mode'),
                subtitle: Text(
                  Env.useFakes ? 'Demo (USE_FAKES=true)' : 'Live API',
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.public),
                title: const Text('Environment'),
                subtitle: Text(_environment),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.dns_outlined),
                title: const Text('API host'),
                subtitle: Text(_apiHost),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
