import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../core/network/secure_storage.dart';
import '../data/models/auth_user.dart';
import '../data/repositories/auth_repository.dart';

/// Manages authentication state across the app.
class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepo;

  AuthUser? _user;
  bool _isLoading = false;
  String? _error;

  // For MFA flow — stores userId between login and verify steps
  String? _pendingMfaUserId;

  AuthProvider(ApiClient apiClient)
      : _authRepo = AuthRepository(apiClient);

  AuthUser? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null && _user!.token.isNotEmpty;
  String? get pendingMfaUserId => _pendingMfaUserId;

  /// Attempt login. Returns true on success, false otherwise.
  /// If MFA is required, sets [pendingMfaUserId] for the verify step.
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await _authRepo.login(email.trim(), password);

      if (user.mfaRequired) {
        _pendingMfaUserId = user.id;
        _isLoading = false;
        notifyListeners();
        return false; // Caller should show MFA screen
      }

      _user = user;
      _pendingMfaUserId = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      if (e.toString().contains('Failed to fetch') ||
          e.toString().contains('SocketException') ||
          e.toString().contains('Connection') ||
          e.toString().contains('ClientException')) {
        _error = 'Cannot reach server. Make sure the backend is running.';
      } else {
        _error = e.toString().replaceAll('Exception: ', '');
      }
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Verify MFA code and complete login.
  Future<bool> verify2fa(String code) async {
    if (_pendingMfaUserId == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await _authRepo.verify2fa(_pendingMfaUserId!, code);
      _user = user;
      _pendingMfaUserId = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Try to restore a previous session from secure storage.
  Future<bool> tryAutoLogin() async {
    final hasSession = await _authRepo.hasSession();
    if (!hasSession) return false;

    final userId = await SecureStorage.getUserId();
    final fullName = await SecureStorage.getFullName();
    final email = await SecureStorage.getEmail();
    final role = await SecureStorage.getRole();
    final token = await SecureStorage.getToken();
    final tenantId = await SecureStorage.getTenantId();

    if (userId == null || token == null) return false;

    _user = AuthUser(
      id: userId,
      fullName: fullName ?? 'User',
      email: email ?? '',
      role: role ?? 'student',
      token: token,
      tenantId: tenantId,
    );
    notifyListeners();
    return true;
  }

  /// Logout and clear all stored data.
  Future<void> logout() async {
    await _authRepo.logout();
    _user = null;
    _pendingMfaUserId = null;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
