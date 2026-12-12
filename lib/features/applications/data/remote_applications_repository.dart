import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/core/network/api_client.dart';
import 'package:interntrack_flutter/core/domain/internship_reference.dart';

import '../domain/applications_repository.dart';
import '../domain/internship_application.dart';

class RemoteApplicationsRepository implements ApplicationsRepository {
  const RemoteApplicationsRepository({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<List<InternshipApplication>> fetchApplications() async {
    final response = await apiClient.getJson('/applications');
    Object? rawList = response;
    if (response is Map<String, dynamic>) {
      rawList = response['items'] ?? response['applications'];
    }
    if (rawList is! List<Object?>) {
      throw BadResponseException.field(
        '<root>',
        expected: 'array or object containing items/applications array',
        actual: rawList,
      );
    }
    return rawList
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw BadResponseException.field(
              '<item>',
              expected: 'object',
              actual: item,
            );
          }
          return InternshipApplication.fromJson(item);
        })
        .toList(growable: false);
  }

  @override
  Future<InternshipApplication> submitApplication({
    required InternshipReference internship,
    String? coverLetter,
  }) async {
    final normalizedCoverLetter = coverLetter?.trim();
    final response = await apiClient.postJson(
      '/applications',
      body: {
        'internshipId': internship.id,
        if (normalizedCoverLetter != null && normalizedCoverLetter.isNotEmpty)
          'coverLetter': normalizedCoverLetter,
      },
    );
    if (response is! Map<String, dynamic>) {
      throw BadResponseException.field(
        '<root>',
        expected: 'object',
        actual: response,
      );
    }
    return InternshipApplication.fromJson(response);
  }
}
