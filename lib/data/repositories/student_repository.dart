import 'dart:convert';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/dashboard_data.dart';

/// Handles all student data API calls (dashboard, courses, labs).
class StudentRepository {
  final ApiClient _api;

  StudentRepository(this._api);

  /// Fetch the combined mobile dashboard data in a single call.
  Future<DashboardData> getMobileDashboard(String studentId) async {
    final response = await _api.get(
      ApiConstants.mobileDashboard(studentId),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return DashboardData.fromJson(data);
    } else {
      throw Exception('Failed to load dashboard data.');
    }
  }

  /// Fetch labs for a specific course.
  Future<Map<String, dynamic>> getCourseLabs(
      String studentId, String courseId) async {
    final response = await _api.get(
      ApiConstants.courseLabs(studentId, courseId),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to load course labs.');
    }
  }

  /// Fetch lab results for a submitted lab.
  Future<Map<String, dynamic>> getLabResults(
      String studentId, String labId) async {
    final response = await _api.get(
      ApiConstants.labResults(studentId, labId),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to load lab results.');
    }
  }
}
