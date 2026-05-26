// lib/services/auth_service.dart
import '../utils/constants.dart';
import 'api_service.dart';
import '../models/user_model.dart';

class AuthService {
  final _api = ApiService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _api.post(
      AppConstants.authLogin,
      {'email': email, 'password': password},
      auth: false,
    );
    // Guardar tokens
    final data = res['data'] as Map<String, dynamic>;
    await _api.saveTokens(
      data['accessToken'] as String,
      data['refreshToken'] as String,
    );
    return data;
  }

  Future<Map<String, dynamic>> register({
    required String nombre,
    required String apellido,
    required String email,
    required String password,
    required String rol,
    String? telefono,
  }) async {
    return await _api.post(
      AppConstants.authRegister,
      {
        'nombre':   nombre,
        'apellido': apellido,
        'email':    email,
        'password': password,
        'rol':      rol,
        if (telefono != null) 'telefono': telefono,
      },
      auth: false,
    );
  }

  Future<void> logout() async {
    try {
      await _api.post(AppConstants.authLogout, {});
    } catch (_) {}
    await _api.clearTokens();
  }

  Future<UserModel> getMe() async {
    final res = await _api.get(AppConstants.usuariosMe);
    return UserModel.fromJson(res['data'] as Map<String, dynamic>);
  }
}
