// lib/controllers/auth_controller.dart
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

class AuthController extends ChangeNotifier {
  final _authService = AuthService();

  UserModel? _currentUser;
  bool _loading = false;
  String? _error;

  UserModel? get currentUser  => _currentUser;
  bool        get isAuthenticated => _currentUser != null;
  bool        get loading     => _loading;
  String?     get error       => _error;

  // ── Login ────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      final data = await _authService.login(email, password);
      _currentUser = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      _error = null;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error de conexión. Verifica tu internet.';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Register ─────────────────────────────────────────
  Future<bool> register({
    required String nombre,
    required String apellido,
    required String email,
    required String password,
    required String rol,
    String? telefono,
  }) async {
    _setLoading(true);
    try {
      await _authService.register(
        nombre:   nombre,
        apellido: apellido,
        email:    email,
        password: password,
        rol:      rol,
        telefono: telefono,
      );
      _error = null;
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _error = 'Error de conexión.';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Refresh user ──────────────────────────────────────
  Future<void> refreshUser() async {
    try {
      _currentUser = await _authService.getMe();
      notifyListeners();
    } catch (_) {}
  }

  // ── Logout ────────────────────────────────────────────
  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    _error = null;
    notifyListeners();
  }

  // ── Try auto login from stored token ─────────────────
  Future<void> tryAutoLogin() async {
    // FIX: no llamar notifyListeners() durante el build inicial.
    _loading = true;
    await Future.microtask(() {}); // cede el control al framework
    notifyListeners();
    try {
      final token = await ApiService().accessToken;
      if (token != null) {
        // FIX: timeout de 8s para evitar pantalla de carga infinita
        _currentUser = await _authService.getMe()
            .timeout(const Duration(seconds: 8));
      }
    } catch (_) {
      // Si falla o timeout → simplemente no hay sesión, ir al login
      _currentUser = null;
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }
}