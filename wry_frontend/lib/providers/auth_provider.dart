import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:wry_frontend/models/user_model.dart';
import 'package:wry_frontend/services/api_client.dart';
import 'package:wry_frontend/services/api_exception.dart';
import 'package:wry_frontend/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  String? _token;
  String? get token => _token;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated => _token != null;

  String? get role => _currentUser?.role;

  AuthProvider() {
    _restoreSession();
  }

  Future<bool> login({required String email, required String password}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _authService.login(email: email, password: password);
      return await _saveSession(data);
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Ha ocurrido un error inesperado.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> registerUser({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? phone,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _authService.registerUser(
        name: name,
        email: email,
        password: password,
        passwordConfirm: passwordConfirmation,
        phone: phone,
      );
      return await _saveSession(data);
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo completar el registro.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    final tokenToRevoke = _token;
    ApiClient.token = tokenToRevoke;

    _token = null;
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();

    if (tokenToRevoke != null) {
      await _authService.logout();
    }

    if (ApiClient.token == tokenToRevoke) {
      ApiClient.token = null;
    }

    try {
      await _storage.delete(key: 'token');
      await _storage.delete(key: 'user_data');
    } catch (_) {
      return;
    }
  }

  Future<bool> establishSession(Map<String, dynamic> data) async {
    return _saveSession(data);
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> _saveSession(Map<String, dynamic> data) async {
    final token = data['access_token'];
    final userJson = data['user'];

    if (token == null || userJson is! Map) {
      _errorMessage = 'El servidor devolvió una respuesta no válida.';
      return false;
    }

    _token = token.toString();
    ApiClient.token = _token;
    _currentUser = UserModel.fromJson(Map<String, dynamic>.from(userJson));

    await _persistSession();
    return true;
  }

  Future<void> _persistSession() async {
    final token = _token;
    final user = _currentUser;
    if (token == null || user == null) return;

    try {
      await _storage.write(key: 'token', value: token);
      await _storage.write(key: 'user_data', value: jsonEncode(user.toJson()));
    } catch (error) {
      debugPrint('No se pudo guardar la sesión: $error');
    }
  }

  Future<void> _restoreSession() async {
    try {
      final savedToken = await _storage.read(key: 'token');
      final savedUser = await _storage.read(key: 'user_data');
      if (savedToken != null && savedUser != null) {
        final decoded = jsonDecode(savedUser);
        if (decoded is Map && _token == null) {
          _token = savedToken;
          ApiClient.token = savedToken;
          _currentUser = UserModel.fromJson(Map<String, dynamic>.from(decoded));
        }
      }
    } catch (error) {
      debugPrint('No se pudo restaurar la sesión: $error');
      try {
        await _storage.delete(key: 'token');
        await _storage.delete(key: 'user_data');
      } catch (_) {
        return;
      }
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }
}
