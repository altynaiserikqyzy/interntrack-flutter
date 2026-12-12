import 'package:flutter_test/flutter_test.dart';
import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/features/profile/domain/student_profile.dart';

void main() {
  test('parses and serializes a student profile', () {
    final profile = StudentProfile.fromJson(_profileJson());
    expect(profile.fullName, 'Aruzhan Student');
    expect(profile.graduationYear, 2027);
    expect(profile.skills, ['Java', 'Flutter']);
    expect(
      StudentProfile.fromJson(profile.toJson()).githubUrl,
      'https://github.com/aruzhan',
    );
  });

  test('copyWith can update and clear optional links', () {
    final profile = StudentProfile.fromJson(_profileJson());
    final updated = profile.copyWith(fullName: 'Aruzhan S.', githubUrl: null);
    expect(updated.fullName, 'Aruzhan S.');
    expect(updated.githubUrl, isNull);
  });

  test('invalid payload values throw BadResponseException', () {
    expect(
      () => StudentProfile.fromJson({
        ..._profileJson(),
        'skills': ['Java', 7],
      }),
      throwsA(isA<BadResponseException>()),
    );
    expect(
      () => StudentProfile.fromJson({..._profileJson(), 'fullName': 12}),
      throwsA(isA<BadResponseException>()),
    );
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
  'githubUrl': 'https://github.com/aruzhan',
};
