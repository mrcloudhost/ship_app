import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/api/api_client.dart';

class AuthService {
  final ApiClient _apiClient;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  AuthService(this._apiClient);

  Future<bool> login(String username, String password) async {
    try {
      // Sesuai dengan Backend endpoint: /login
      final response = await _apiClient.dio.post(
        '/login',
        data: {"username": username, "password": password},
      );

      if (response.statusCode == 200) {
        // Backend mengembalikan JSON: {"token": "..."}
        final token = response.data['token'];
        await _storage.write(key: 'auth_token', value: token);
        return true;
      }
      return false;
    } catch (e) {
      print("Login Gagal: $e");
      return false;
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'auth_token');
  }
}
