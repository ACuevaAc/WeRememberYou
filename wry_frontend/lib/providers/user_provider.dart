import 'package:flutter/foundation.dart';
import 'package:wry_frontend/models/user_model.dart';
import 'package:wry_frontend/services/api_exception.dart';
import 'package:wry_frontend/services/user_service.dart';

class UserProvider extends ChangeNotifier {
  final UserService _userService = UserService();

  List<UserModel> _users = const [];
  List<UserModel> get users => _users;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchUsers(String token) async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _users = await _userService.fetchUsers(token);
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'No se pudo cargar la lista de usuarios.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleActive(int id, String token) async {
    _errorMessage = null;
    try {
      await _userService.toggleActive(id, token);
      _users = _users
          .map(
            (user) =>
                user.id == id ? user.copyWith(isActive: !user.isActive) : user,
          )
          .toList(growable: false);
      notifyListeners();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo actualizar el usuario.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteUser(int id, String token) async {
    _errorMessage = null;
    try {
      await _userService.deleteUser(id, token);
      _users = _users.where((user) => user.id != id).toList(growable: false);
      notifyListeners();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo borrar el usuario.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateUser({
    required int id,
    required String token,
    required String name,
    required String email,
    required String role,
    String? phone,
  }) async {
    _errorMessage = null;
    try {
      final updated = await _userService.updateUser(
        id: id,
        token: token,
        name: name,
        email: email,
        role: role,
        phone: phone,
      );
      _users = _users
          .map((user) => user.id == id ? updated : user)
          .toList(growable: false);
      notifyListeners();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo actualizar el usuario.';
      notifyListeners();
      return false;
    }
  }

  void clear() {
    _users = const [];
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }
}
