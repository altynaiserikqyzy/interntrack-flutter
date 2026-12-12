import 'student_profile.dart';

abstract interface class ProfileRepository {
  Future<StudentProfile> fetchProfile();

  Future<StudentProfile> updateProfile(StudentProfile profile);
}
