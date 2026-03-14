import '../constants/api_constants.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthService {
  /// Login — returns error message string, or null on success
  static Future<String?> login({
    required String email,
    required String password,
  }) async {
    final result = await ApiService.post(ApiConstants.login, {
      'email': email,
      'password': password,
    });

    if (result['success'] == true) {
      final user = result['user'];
      await StorageService.saveSession(
        userId: int.parse(user['id'].toString()),
        name: user['name'],
        email: user['email'],
        role: user['role'],
        grade: user['grade'],
        profileImage: user['profile_image'],
      );
      return null; // success
    }

    return result['message'] ?? 'Login failed. Please try again.';
  }

  /// Register — returns error message string, or null on success
  static Future<String?> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? grade,
  }) async {
    final body = {
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      if (grade != null) 'grade': grade,
    };

    final result = await ApiService.post(ApiConstants.register, body);

    if (result['success'] == true) {
      return null; // success
    }

    return result['message'] ?? 'Registration failed. Please try again.';
  }

  /// Logout — clears local session
  static Future<void> logout() async {
    await StorageService.clearSession();
  }
}