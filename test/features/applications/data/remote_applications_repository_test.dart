import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/core/network/api_client.dart';
import 'package:interntrack_flutter/features/applications/data/remote_applications_repository.dart';
import 'package:interntrack_flutter/features/catalogue/domain/internship.dart';

void main() {
  final applicationJson = <String, dynamic>{
    'id': 'a-1',
    'internshipId': 'flutter-mobile',
    'internshipTitle': 'Flutter Intern',
    'company': 'BrightApps',
    'status': 'submitted',
    'appliedAt': '2026-12-10T09:30:00.000Z',
  };

  test('GET parses list and wrapped list responses', () async {
    for (final responseBody in [
      [applicationJson],
      {
        'items': [applicationJson],
      },
      {
        'applications': [applicationJson],
      },
    ]) {
      final apiClient = ApiClient(
        baseUrl: Uri.parse('https://example.test/api/'),
        client: MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.path, '/api/applications');
          return http.Response(jsonEncode(responseBody), 200);
        }),
      );
      final repository = RemoteApplicationsRepository(apiClient: apiClient);
      expect((await repository.fetchApplications()).single.id, 'a-1');
      apiClient.close();
    }
  });

  test('POST sends internship and non-empty cover letter', () async {
    late http.Request request;
    final apiClient = ApiClient(
      baseUrl: Uri.parse('https://example.test/'),
      client: MockClient((captured) async {
        request = captured;
        return http.Response(jsonEncode(applicationJson), 201);
      }),
    );
    final repository = RemoteApplicationsRepository(apiClient: apiClient);

    final result = await repository.submitApplication(
      internship: _internship(),
      coverLetter: '  I would love to join.  ',
    );

    expect(request.method, 'POST');
    expect(jsonDecode(request.body), {
      'internshipId': 'flutter-mobile',
      'coverLetter': 'I would love to join.',
    });
    expect(result.id, 'a-1');
    apiClient.close();
  });

  test('malformed response JSON maps to BadResponseException', () async {
    final apiClient = ApiClient(
      baseUrl: Uri.parse('https://example.test/'),
      client: MockClient((_) async => http.Response('{bad json', 200)),
    );
    final repository = RemoteApplicationsRepository(apiClient: apiClient);

    await expectLater(
      repository.fetchApplications(),
      throwsA(isA<BadResponseException>()),
    );
    apiClient.close();
  });
}

Internship _internship() => Internship(
  id: 'flutter-mobile',
  title: 'Flutter Intern',
  company: 'BrightApps',
  location: 'Remote',
  format: InternshipFormat.remote,
  stipend: 'Paid',
  deadline: DateTime.utc(2027),
  description: 'Build apps.',
  skills: const ['Flutter'],
);
