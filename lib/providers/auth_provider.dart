import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  static const String _userPrefKey = 'airbnb_user_session';

  AuthProvider() {
    _loadUserFromPrefs();
  }

  Future<void> _loadUserFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userPrefKey);
      if (userJson != null) {
        final decoded = jsonDecode(userJson);
        final role = decoded['role'] == 'arrendatario' ? UserRole.arrendatario : UserRole.cliente;
        _currentUser = UserModel.fromJson(decoded, role: role);
        notifyListeners();
      }
    } catch (_) {
      // Si falla la carga, simplemente inicia sin sesión previa
    }
  }

  Future<void> _saveUserToPrefs(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userPrefKey, jsonEncode(user.toJson()));
    } catch (_) {}
  }

  Future<void> _clearUserFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userPrefKey);
    } catch (_) {}
  }

  Future<bool> loginCliente(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;

    final result = await _authService.loginCliente(email: email, password: password);
    _setLoading(false);

    if (result.isSuccess && result.data != null) {
      _currentUser = result.data;
      await _saveUserToPrefs(_currentUser!);
      notifyListeners();
      return true;
    } else {
      _errorMessage = result.errorMessage ?? 'Error al iniciar sesión';
      notifyListeners();
      return false;
    }
  }

  Future<bool> registroCliente({
    required String nombre,
    required String email,
    required String password,
    required String telefono,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    final result = await _authService.registroCliente(
      nombre: nombre,
      email: email,
      password: password,
      telefono: telefono,
    );
    _setLoading(false);

    if (result.isSuccess && result.data != null) {
      _currentUser = result.data;
      await _saveUserToPrefs(_currentUser!);
      notifyListeners();
      return true;
    } else {
      _errorMessage = result.errorMessage ?? 'Error al registrar cliente';
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginArrendatario(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;

    final result = await _authService.loginArrendatario(email: email, password: password);
    _setLoading(false);

    if (result.isSuccess && result.data != null) {
      _currentUser = result.data;
      await _saveUserToPrefs(_currentUser!);
      notifyListeners();
      return true;
    } else {
      _errorMessage = result.errorMessage ?? 'Error al iniciar sesión';
      notifyListeners();
      return false;
    }
  }

  Future<bool> registroArrendatario({
    required String nombre,
    required String email,
    required String password,
    required String telefono,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    final result = await _authService.registroArrendatario(
      nombre: nombre,
      email: email,
      password: password,
      telefono: telefono,
    );
    _setLoading(false);

    if (result.isSuccess && result.data != null) {
      _currentUser = result.data;
      await _saveUserToPrefs(_currentUser!);
      notifyListeners();
      return true;
    } else {
      _errorMessage = result.errorMessage ?? 'Error al registrar arrendatario';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    await _clearUserFromPrefs();
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
