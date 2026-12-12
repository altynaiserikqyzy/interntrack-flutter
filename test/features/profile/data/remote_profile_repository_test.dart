import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/core/network/api_client.dart';
import 'package:interntrack_flutter/features/profile/data/remote_profile_repository.dart';
import 'package:interntrack_flutter/features/profile/domain/student_profile.dart';

void main() {
  test('GET /profile parses profile response', () async {
    final api = ApiClient(
      baseUrl: Uri.parse('https://example.test/api/'),
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/profile');
        return http.Response(jsonEncode(_profileJson()), 200);
      }),
    );
    final repository = RemoteProfileRepository(apiClient: api);

    final profile = await repository.fetchProfile();

    expect(profile.id, 'student-1');
    api.close();
  });

  test('PUT /profile sends changed profile and parses result', () async {
    late http.Request captured;
    final api = ApiClient(
      baseUrl: Uri.parse('https://example.test/'),
      client: MockClient((request) async {
        captured = request;
        return http.Response(jsonEncode(_profileJson()), 200);
      }),
    );
    final repository = RemoteProfileRepository(apiClient: api);
    final profile = StudentProfile.fromJson(_profileJson());

    await repository.updateProfile(profile);

    expect(captured.method, 'PUT');
    expect(captured.url.path, '/profile');
    expect(jsonDecode(captured.body)['fullName'], profile.fullName);
    api.close();
  });

  test('invalid response object throws BadResponseException', () async {
    final api = ApiClient(
      baseUrl: Uri.parse('https://example.test/'),
      client: MockClient((_) async => http.Response('[]', 200)),
    );
    final repository = RemoteProfileRepository(apiClient: api);

    await expectLater(
      repository.fetchProfile(),
      throwsA(isA<BadResponseException>()),
    );
    api.close();
  });
}

Map<String, dynamic> _profileJson() => {
  'id': 'student-1',
  'fullName': 'Aruzhan Student',
  'email': 'aruzhan@example.com',
  'university': 'KBTU',
  'major': 'Information Systems',
  'graduationYear': 2027,
  'skills': ['Java', 'Flutter'],
};
