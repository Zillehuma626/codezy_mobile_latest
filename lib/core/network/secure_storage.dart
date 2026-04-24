import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Wrapper around flutter_secure_storage for JWT token management.
class SecureStorage {
  static const _storage = FlutterSecureStorage();

  static const _tokenKey = 'jwt_token';
  static const _userIdKey = 'user_id';
  static const _roleKey = 'user_role';
  static const _tenantIdKey = 'tenant_id';
  static const _fullNameKey = 'full_name';
  static const _emailKey = 'user_email';

  // --- Token ---
  static Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  static Future<String?> getToken() => _storage.read(key: _tokenKey);

  static Future<void> deleteToken() => _storage.delete(key: _tokenKey);

  // --- User data ---
  static Future<void> saveUserData({
    required String userId,
    required String role,
    String? tenantId,
    String? fullName,
    String? email,
  }) async {
    await _storage.write(key: _userIdKey, value: userId);
    await _storage.write(key: _roleKey, value: role);
    if (tenantId != null) {
      await _storage.write(key: _tenantIdKey, value: tenantId);
    }
    if (fullName != null) {
      await _storage.write(key: _fullNameKey, value: fullName);
    }
    if (email != null) {
      await _storage.write(key: _emailKey, value: email);
    }
  }

  static Future<String?> getUserId() => _storage.read(key: _userIdKey);
  static Future<String?> getRole() => _storage.read(key: _roleKey);
  static Future<String?> getTenantId() => _storage.read(key: _tenantIdKey);
  static Future<String?> getFullName() => _storage.read(key: _fullNameKey);
  static Future<String?> getEmail() => _storage.read(key: _emailKey);

  /// Clear all stored data on logout.
  static Future<void> clearAll() => _storage.deleteAll();
}
