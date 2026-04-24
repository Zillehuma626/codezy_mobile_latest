import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import 'secure_storage.dart';

/// Centralized HTTP client that attaches JWT tokens automatically.
class ApiClient {
  final http.Client _client = http.Client();

  /// GET request with automatic auth header.
  Future<http.Response> get(String path) async {
    final token = await SecureStorage.getToken();
    final response = await _client.get(
      Uri.parse('${ApiConstants.baseUrl}$path'),
      headers: _headers(token),
    );
    _checkUnauthorized(response);
    return response;
  }

  /// POST request with automatic auth header and JSON body.
  Future<http.Response> post(String path, {Map<String, dynamic>? body}) async {
    final token = await SecureStorage.getToken();
    final response = await _client.post(
      Uri.parse('${ApiConstants.baseUrl}$path'),
      headers: _headers(token),
      body: body != null ? jsonEncode(body) : null,
    );
    _checkUnauthorized(response);
    return response;
  }

  /// PATCH request with automatic auth header.
  Future<http.Response> patch(String path, {Map<String, dynamic>? body}) async {
    final token = await SecureStorage.getToken();
    final response = await _client.patch(
      Uri.parse('${ApiConstants.baseUrl}$path'),
      headers: _headers(token),
      body: body != null ? jsonEncode(body) : null,
    );
    _checkUnauthorized(response);
    return response;
  }

  /// DELETE request with automatic auth header.
  Future<http.Response> delete(String path, {Map<String, dynamic>? body}) async {
    final token = await SecureStorage.getToken();
    final response = await _client.delete(
      Uri.parse('${ApiConstants.baseUrl}$path'),
      headers: _headers(token),
      body: body != null ? jsonEncode(body) : null,
    );
    _checkUnauthorized(response);
    return response;
  }

  Map<String, String> _headers(String? token) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// Throws a specific exception when token is expired / invalid.
  void _checkUnauthorized(http.Response response) {
    if (response.statusCode == 401) {
      throw UnauthorizedException('Session expired. Please login again.');
    }
  }

  void dispose() => _client.close();
}

class UnauthorizedException implements Exception {
  final String message;
  UnauthorizedException(this.message);

  @override
  String toString() => message;
}
