/// Represents the authenticated user session.
class AuthUser {
  final String id;
  final String fullName;
  final String email;
  final String role;
  final String token;
  final String? tenantId;
  final String? classId;
  final bool mfaRequired;

  AuthUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.token,
    this.tenantId,
    this.classId,
    this.mfaRequired = false,
  });

  factory AuthUser.fromLoginResponse(Map<String, dynamic> json) {
    return AuthUser(
      id: json['userId']?.toString() ?? '',
      fullName: json['fullName'] ?? 'User',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      token: json['token'] ?? '',
      tenantId: json['tenantId']?.toString(),
      classId: json['classId']?.toString(),
      mfaRequired: json['mfaRequired'] ?? false,
    );
  }
}
