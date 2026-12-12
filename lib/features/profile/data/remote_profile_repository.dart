import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/core/network/api_client.dart';

import '../domain/profile_repository.dart';
import '../domain/student_profile.dart';

class RemoteProfileRepository implements ProfileRepository {
  const RemoteProfileRepository({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<StudentProfile> fetchProfile() async =>
      StudentProfile.fromJson(_asObject(await apiClient.getJson('/profile')));

  @override
  Future<StudentProfile> updateProfile(StudentProfile profile) async =>
      StudentProfile.fromJson(
        _asObject(await apiClient.putJson('/profile', body: profile.toJson())),
      );

  Map<String, dynamic> _asObject(Object? value) {
    if (value is Map<String, dynamic>) return value;
    throw BadResponseException.field(
      '<root>',
      expected: 'object',
      actual: value,
    );
  }
}
