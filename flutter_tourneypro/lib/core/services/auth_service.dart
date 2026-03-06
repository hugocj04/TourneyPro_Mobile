import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/api_service.dart';
import 'package:flutter_tourneypro/core/services/storage_service.dart';

class AuthService {
  final ApiService _api = ApiService();

  Future<AuthResponse> register({
    required String nombre,
    required String apellidos,
    required String email,
    required String password,
    required String rol,
  }) async {
    final data = await _api.post(
      'register',
      {
        'nombre': nombre,
        'apellidos': apellidos,
        'email': email,
        'password': password,
        'password_confirmation': password,
        'rol': rol,
      },
      requiresAuth: false,
    );

    final response = AuthResponse.fromJson(data as Map<String, dynamic>);

    await StorageService.saveToken(response.token);
    await StorageService.saveUser(response.user);

    return response;
  }

  Future<AuthResponse> login(String email, String password) async {
    final data = await _api.post(
      'login',
      {'email': email, 'password': password},
      requiresAuth: false,
    );

    final response =
        AuthResponse.fromJson(data as Map<String, dynamic>);

    await StorageService.saveToken(response.token);
    await StorageService.saveUser(response.user);

    return response;
  }

  Future<void> logout() async {
    try {
      await _api.post('logout', {});
    } catch (_) {
      
    } finally {
      await StorageService.clearAll();
    }
  }

  Future<Usuario?> getCurrentUser() async {
    try {
      final data = await _api.get('user');
      final user = Usuario.fromJson(data as Map<String, dynamic>);
      await StorageService.saveUser(user); 
      return user;
    } catch (_) {
      return null;
    }
  }
}
