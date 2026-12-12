import 'package:flutter/foundation.dart';
import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/core/domain/application_summary.dart';
import 'package:interntrack_flutter/core/domain/internship_reference.dart';
import 'package:interntrack_flutter/core/domain/application_actions.dart';

import '../domain/application_status.dart';
import '../domain/applications_repository.dart';
import '../domain/internship_application.dart';

enum ApplicationsStatus { initial, loading, loaded, error }

class ApplicationsNotifier extends ChangeNotifier
    implements ApplicationActions {
  ApplicationsNotifier({required this.repository});

  final ApplicationsRepository repository;

  ApplicationsStatus _status = ApplicationsStatus.initial;
  List<InternshipApplication> _items = const [];
  ApiException? _error;
  bool _isSubmitting = false;

  ApplicationsStatus get status => _status;
  List<InternshipApplication> get items => List.unmodifiable(_items);
  ApiException? get error => _error;
  @override
  bool get isSubmitting => _isSubmitting;
  @override
  int get totalApplicationsCount => _items.length;
  @override
  int get activeApplicationsCount => _items
      .where(
        (application) =>
            application.status == ApplicationStatus.submitted ||
            application.status == ApplicationStatus.underReview ||
            application.status == ApplicationStatus.interview,
      )
      .length;

  @override
  ApplicationSummary applicationSummaryFor(InternshipReference internship) =>
      ApplicationSummary.fromApplications(
        internship: internship,
        applicationInternshipIds: _items.map(
          (application) => application.internshipId,
        ),
      );

  Future<void> load() async {
    _status = ApplicationsStatus.loading;
    _error = null;
    notifyListeners();
    try {
      _items = await repository.fetchApplications();
      _status = ApplicationsStatus.loaded;
    } on ApiException catch (error) {
      _error = error;
      _status = ApplicationsStatus.error;
    } catch (error) {
      _error = BadResponseException(
        message: 'Could not load applications: $error',
      );
      _status = ApplicationsStatus.error;
    }
    notifyListeners();
  }

  @override
  bool hasApplied(String internshipId) =>
      _items.any((application) => application.internshipId == internshipId);

  @override
  Future<InternshipApplication> apply({
    required InternshipReference internship,
    String? coverLetter,
  }) async {
    _isSubmitting = true;
    _error = null;
    notifyListeners();
    try {
      final application = await repository.submitApplication(
        internship: internship,
        coverLetter: coverLetter,
      );
      _items = [application, ..._items];
      _status = ApplicationsStatus.loaded;
      return application;
    } on ApiException catch (error) {
      _error = error;
      rethrow;
    } catch (error) {
      final mappedError = BadResponseException(
        message: 'Could not submit application: $error',
      );
      _error = mappedError;
      throw mappedError;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
