import 'package:interntrack_flutter/core/api/api_exception.dart';

class StudentProfile {
  StudentProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.university,
    required this.major,
    required this.graduationYear,
    required List<String> skills,
    this.githubUrl,
    this.resumeUrl,
  }) : skills = List<String>.unmodifiable(skills);

  final String id;
  final String fullName;
  final String email;
  final String university;
  final String major;
  final int graduationYear;
  final List<String> skills;
  final String? githubUrl;
  final String? resumeUrl;

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    final rawSkills = json['skills'];
    if (rawSkills is! List<Object?> ||
        rawSkills.any((skill) => skill is! String)) {
      throw BadResponseException.field(
        'skills',
        expected: 'List<String>',
        actual: rawSkills,
      );
    }
    return StudentProfile(
      id: json.requireString('id'),
      fullName: json.requireString('fullName'),
      email: json.requireString('email'),
      university: json.requireString('university'),
      major: json.requireString('major'),
      graduationYear: json.requireInt('graduationYear'),
      skills: rawSkills.cast<String>(),
      githubUrl: json.optionalString('githubUrl'),
      resumeUrl: json.optionalString('resumeUrl'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'university': university,
    'major': major,
    'graduationYear': graduationYear,
    'skills': skills,
    'githubUrl': githubUrl,
    'resumeUrl': resumeUrl,
  };

  StudentProfile copyWith({
    String? id,
    String? fullName,
    String? email,
    String? university,
    String? major,
    int? graduationYear,
    List<String>? skills,
    Object? githubUrl = _unset,
    Object? resumeUrl = _unset,
  }) => StudentProfile(
    id: id ?? this.id,
    fullName: fullName ?? this.fullName,
    email: email ?? this.email,
    university: university ?? this.university,
    major: major ?? this.major,
    graduationYear: graduationYear ?? this.graduationYear,
    skills: skills ?? this.skills,
    githubUrl: identical(githubUrl, _unset)
        ? this.githubUrl
        : githubUrl as String?,
    resumeUrl: identical(resumeUrl, _unset)
        ? this.resumeUrl
        : resumeUrl as String?,
  );

  static const Object _unset = Object();
}
