import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/core/domain/internship_reference.dart';

/// Work arrangement advertised for an internship.
enum InternshipFormat { remote, hybrid, onsite }

/// Immutable internship listing.
class Internship implements InternshipReference {
  Internship({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.format,
    required this.stipend,
    required this.deadline,
    required this.description,
    required List<String> skills,
    this.isSaved = false,
  }) : skills = List<String>.unmodifiable(skills);

  @override
  final String id;
  @override
  final String title;
  @override
  final String company;
  final String location;
  final InternshipFormat format;
  final String stipend;
  final DateTime deadline;
  final String description;
  final List<String> skills;
  final bool isSaved;

  factory Internship.fromJson(Map<String, dynamic> json) {
    final rawSkills = json['skills'];
    if (rawSkills is! List<Object?> ||
        rawSkills.any((item) => item is! String)) {
      throw BadResponseException.field(
        'skills',
        expected: 'List<String>',
        actual: rawSkills,
      );
    }
    final rawFormat = json.requireString('format').toLowerCase();
    final format = InternshipFormat.values
        .where((value) => value.name == rawFormat)
        .firstOrNull;
    if (format == null) {
      throw BadResponseException.field(
        'format',
        expected: 'remote, hybrid, or onsite',
        actual: rawFormat,
      );
    }
    final rawDeadline = json['deadline'];
    final deadline = rawDeadline is String
        ? DateTime.tryParse(rawDeadline)
        : null;
    if (deadline == null) {
      throw BadResponseException.field(
        'deadline',
        expected: 'ISO-8601 date',
        actual: rawDeadline,
      );
    }
    final rawStipend = json['stipend'];
    return Internship(
      id: json.requireString('id'),
      title: json.requireString('title'),
      company: json.requireString('company'),
      location: json.requireString('location'),
      format: format,
      stipend: rawStipend is String || rawStipend is num
          ? rawStipend.toString()
          : (throw BadResponseException.field(
              'stipend',
              expected: 'String or number',
              actual: rawStipend,
            )),
      deadline: deadline,
      description: json.requireString('description'),
      skills: rawSkills.cast<String>(),
      isSaved: json['isSaved'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'company': company,
    'location': location,
    'format': format.name,
    'stipend': stipend,
    'deadline': deadline.toIso8601String(),
    'description': description,
    'skills': skills,
    'isSaved': isSaved,
  };

  Internship copyWith({
    String? id,
    String? title,
    String? company,
    String? location,
    InternshipFormat? format,
    String? stipend,
    DateTime? deadline,
    String? description,
    List<String>? skills,
    bool? isSaved,
  }) => Internship(
    id: id ?? this.id,
    title: title ?? this.title,
    company: company ?? this.company,
    location: location ?? this.location,
    format: format ?? this.format,
    stipend: stipend ?? this.stipend,
    deadline: deadline ?? this.deadline,
    description: description ?? this.description,
    skills: skills ?? this.skills,
    isSaved: isSaved ?? this.isSaved,
  );
}
