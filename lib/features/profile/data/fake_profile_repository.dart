import '../domain/profile_repository.dart';
import '../domain/student_profile.dart';

class FakeProfileRepository implements ProfileRepository {
  StudentProfile _profile = StudentProfile(
    id: 'student-001',
    fullName: 'Altynai Rgalbekova',
    email: 'altynai@example.com',
    university: 'Kazakh-British Technical University (KBTU), Almaty',
    major: 'Information Systems',
    graduationYear: 2027,
    skills: const ['Java', 'Spring Boot', 'Flutter', 'Dart', 'SQL'],
    githubUrl: 'https://github.com/altynai',
  );

  @override
  Future<StudentProfile> fetchProfile() async => _profile;

  @override
  Future<StudentProfile> updateProfile(StudentProfile profile) async {
    _profile = profile;
    return _profile;
  }
}
