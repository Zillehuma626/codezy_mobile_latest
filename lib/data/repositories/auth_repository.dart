import 'dart:convert';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/secure_storage.dart';
import '../models/auth_user.dart';

/// Handles all authentication API calls.
class AuthRepository {
  final ApiClient _api;

  AuthRepository(this._api);

  /// Authenticate with email and password.
  /// Returns [AuthUser] on success, throws on failure.
  Future<AuthUser> login(String email, String password) async {
    final response = await _api.post(
      ApiConstants.login,
      body: {'email': email, 'password': password},
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      // Check if MFA is required
      if (data['mfaRequired'] == true) {
        return AuthUser(
          id: data['userId']?.toString() ?? '',
          fullName: '',
          email: email,
          role: '',
          token: '',
          mfaRequired: true,
        );
      }

      // Check user role — only students can use the mobile app
      if (data['role'] != 'student') {
        throw Exception('This app is only available for students.');
      }

      final user = AuthUser.fromLoginResponse(data);

      // Persist token and user data securely
      await SecureStorage.saveToken(user.token);
      await SecureStorage.saveUserData(
        userId: user.id,
        role: user.role,
        tenantId: user.tenantId,
        fullName: user.fullName,
        email: user.email,
      );

      return user;
    } else if (response.statusCode == 403) {
      throw Exception(data['message'] ?? 'Account access denied.');
    } else if (response.statusCode == 401) {
      throw Exception(data['message'] ?? 'Invalid email or password.');
    } else {
      throw Exception(data['message'] ?? 'Login failed.');
    }
  }

  /// Verify 2FA code after initial login.
  Future<AuthUser> verify2fa(String userId, String code) async {
    final response = await _api.post(
      ApiConstants.verify2fa,
      body: {'userId': userId, 'token': code},
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      final user = AuthUser.fromLoginResponse(data);
      await SecureStorage.saveToken(user.token);
      await SecureStorage.saveUserData(
        userId: user.id,
        role: user.role,
        tenantId: user.tenantId,
        fullName: user.fullName,
        email: user.email,
      );
      return user;
    } else {
      throw Exception(data['message'] ?? '2FA verification failed.');
    }
  }

  /// Check if user has a saved session.
  Future<bool> hasSession() async {
    final token = await SecureStorage.getToken();
    return token != null && token.isNotEmpty;
  }

  /// Clear session on logout.
  Future<void> logout() async {
    await SecureStorage.clearAll();
  }
}
