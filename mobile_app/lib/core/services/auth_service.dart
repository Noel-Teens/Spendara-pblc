import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_client.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final ApiClient _apiClient = ApiClient();

  static const String _tokenKey = 'access_token';
  static const String _userIdKey = 'user_id';
  static const String _emailKey = 'user_email';

  /// Register a new user. Returns the parsed response data on success.
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/register',
      data: {'email': email, 'password': password},
    );

    final body = response.data!;
    if (body['success'] == true) {
      final data = body['data'] as Map<String, dynamic>;
      await _storeSession(
        token: data['access_token'] as String,
        userId: data['user_id'] as String,
        email: data['email'] as String,
      );
      return data;
    } else {
      throw Exception(body['error'] ?? 'Registration failed');
    }
  }

  /// Login an existing user. Returns the parsed response data on success.
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email, 'password': password},
    );

    final body = response.data!;
    if (body['success'] == true) {
      final data = body['data'] as Map<String, dynamic>;
      await _storeSession(
        token: data['access_token'] as String,
        userId: data['user_id'] as String,
        email: data['email'] as String,
      );
      return data;
    } else {
      throw Exception(body['error'] ?? 'Login failed');
    }
  }

  /// Get current user profile details
  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await _apiClient.get<Map<String, dynamic>>('/auth/me');
    final body = response.data!;
    
    if (body['success'] == true) {
      return body['data'] as Map<String, dynamic>;
    } else {
      throw Exception(body['error'] ?? 'Failed to load profile');
    }
  }

  /// Change user password
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      '/auth/password',
      data: {
        'old_password': oldPassword,
        'new_password': newPassword,
      },
    );
    
    final body = response.data!;
    if (body['success'] != true) {
      throw Exception(body['error'] ?? 'Failed to change password');
    }
  }

  /// Request a password reset email
  Future<void> requestPasswordReset(String email) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/forgot-password',
      data: {'email': email},
    );
    
    final body = response.data!;
    if (body['success'] != true) {
      throw Exception(body['error'] ?? 'Failed to request password reset');
    }
  }

  /// Confirm password reset with the code
  Future<void> confirmPasswordReset({
    required String email,
    required String resetCode,
    required String newPassword,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/reset-password',
      data: {
        'email': email,
        'reset_code': resetCode,
        'new_password': newPassword,
      },
    );
    
    final body = response.data!;
    if (body['success'] != true) {
      throw Exception(body['error'] ?? 'Failed to reset password');
    }
  }

  /// Check whether a valid (non-expired) session token exists locally.
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token == null || token.isEmpty) return false;

    // Decode JWT payload and check expiry
    try {
      final parts = token.split('.');
      if (parts.length != 3) return false;

      // JWT payload is base64url-encoded
      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final map = jsonDecode(decoded) as Map<String, dynamic>;

      final exp = map['exp'] as int?;
      if (exp == null) return false;

      final expiry = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      if (DateTime.now().isAfter(expiry)) {
        // Token expired — clear session
        await logout();
        return false;
      }
      return true;
    } catch (_) {
      // Malformed token — treat as logged out
      return false;
    }
  }

  /// Clear the stored session (logout).
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_emailKey);
  }

  /// Get the stored user email.
  Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_emailKey);
  }

  /// Get the stored access token.
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Persist the session data locally.
  Future<void> _storeSession({
    required String token,
    required String userId,
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userIdKey, userId);
    await prefs.setString(_emailKey, email);
  }
}
