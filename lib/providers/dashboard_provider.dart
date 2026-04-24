import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../data/models/dashboard_data.dart';
import '../data/repositories/student_repository.dart';

/// Manages dashboard state — fetches and caches data for the home screen.
class DashboardProvider extends ChangeNotifier {
  final StudentRepository _studentRepo;

  DashboardData? _dashboardData;
  bool _isLoading = false;
  String? _error;

  // Lab filtering state
  String? _selectedCourseFilter;
  String? _selectedStatusFilter;

  DashboardProvider(ApiClient apiClient)
      : _studentRepo = StudentRepository(apiClient);

  DashboardData? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get selectedCourseFilter => _selectedCourseFilter;
  String? get selectedStatusFilter => _selectedStatusFilter;

  // --- Derived getters ---

  StudentProfile? get profile => _dashboardData?.profile;
  int get xp => _dashboardData?.xp ?? 0;
  int get weeklyXp => _dashboardData?.weeklyXp ?? 0;
  int get streak => _dashboardData?.streak ?? 0;
  List<EnrolledCourse> get courses => _dashboardData?.courses ?? [];
  List<Lab> get allLabs => _dashboardData?.labs ?? [];

  /// Returns labs filtered by [_selectedCourseFilter] and [_selectedStatusFilter].
  List<Lab> get filteredLabs {
    var labs = allLabs;

    if (_selectedCourseFilter != null && _selectedCourseFilter!.isNotEmpty) {
      labs = labs.where((l) => l.courseId == _selectedCourseFilter).toList();
    }

    if (_selectedStatusFilter != null && _selectedStatusFilter!.isNotEmpty) {
      labs = labs.where((l) {
        switch (_selectedStatusFilter) {
          case 'Completed':
            return l.status == 'Submitted' || l.status == 'Late Submitted';
          case 'Pending':
            return l.status == 'Pending';
          case 'Expired':
            return l.status == 'Expired';
          default:
            return true;
        }
      }).toList();
    }

    return labs;
  }

  /// Returns labs for the "recent" section on the dashboard (max 3).
  List<Lab> get recentLabs {
    final sorted = List<Lab>.from(allLabs);
    // Show submitted labs first, then pending
    sorted.sort((a, b) {
      if (a.hasSubmitted && !b.hasSubmitted) return -1;
      if (!a.hasSubmitted && b.hasSubmitted) return 1;
      return 0;
    });
    return sorted.take(3).toList();
  }

  /// Unique course names for filtering.
  List<EnrolledCourse> get courseFilterOptions => courses;

  /// Fetch dashboard data from the backend.
  Future<void> loadDashboard(String studentId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _dashboardData = await _studentRepo.getMobileDashboard(studentId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh dashboard data (pull-to-refresh).
  Future<void> refreshDashboard(String studentId) async {
    try {
      _dashboardData = await _studentRepo.getMobileDashboard(studentId);
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  void setCourseFilter(String? courseId) {
    _selectedCourseFilter = courseId;
    notifyListeners();
  }

  void setStatusFilter(String? status) {
    _selectedStatusFilter = status;
    notifyListeners();
  }

  void clearFilters() {
    _selectedCourseFilter = null;
    _selectedStatusFilter = null;
    notifyListeners();
  }
}
