import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../models/user_model.dart';
import '../repositories/audit_log_repository.dart';
import '../repositories/auth_repository.dart';

class AuthService extends ChangeNotifier {
  final _authRepository = AuthRepository();
  final _auditRepository = AuditLogRepository();

  UserModel? _currentUser;
  bool _loading = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get loading => _loading;
  String? get error => _error;
  bool get isAdmin => _currentUser?.role == AppConstants.adminRole;
  bool get isCashier => _currentUser?.role == AppConstants.cashierRole;
  bool get isUser => _currentUser?.role == AppConstants.userRole;

  Future<bool> login(String username, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final user = await _authRepository.login(username, password);
      if (user == null) {
        _error = 'Username atau password salah, atau akun nonaktif.';
        return false;
      }
      _currentUser = user;
      await _auditRepository.log(
        user,
        'Login',
        '${user.name} masuk ke aplikasi',
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> registerUser({
    required String name,
    required String username,
    required String password,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final user = await _authRepository.registerUser(
        name: name,
        username: username,
        password: password,
      );
      _currentUser = user;
      await _auditRepository.log(
        user,
        'Register',
        '${user.name} membuat akun user',
      );
      return true;
    } on Exception catch (e) {
      _error = e.toString().contains('UNIQUE')
          ? 'Username sudah dipakai.'
          : e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _auditRepository.log(
      _currentUser,
      'Logout',
      '${_currentUser?.name ?? 'User'} keluar',
    );
    _currentUser = null;
    notifyListeners();
  }
}
