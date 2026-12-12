import 'catalogue_result.dart';
import 'internship.dart';

abstract interface class CatalogueRepository {
  Future<CatalogueResult> fetchInternships({
    bool forceRefresh = false,
    String query = '',
  });

  Future<Internship> fetchInternshipById(String id);
}
