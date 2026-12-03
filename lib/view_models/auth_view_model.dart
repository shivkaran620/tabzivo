import 'package:flutter/material.dart';
import '../models/auth/login_request_model.dart';
import '../models/auth/register_request_model.dart';
import '../models/auth/user_model.dart';
import '../repositories/auth_repository.dart';
import '../services/api_exception.dart';
import '../services/session_manager.dart';

enum AuthStatus { initial, loading, success, error }

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;
  final SessionManager _sessionManager;

  AuthViewModel({
    AuthRepository? authRepository,
    SessionManager? sessionManager,
  })  : _authRepository = authRepository ?? AuthRepositoryImpl(),
        _sessionManager = sessionManager ?? SessionManager();

  AuthStatus _status = AuthStatus.initial;
  AuthStatus get status => _status;

  bool get isLoading => _status == AuthStatus.loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  /// Checks if a active session exists on device
  Future<bool> checkSession() async {
    final isLoggedIn = await _sessionManager.isLoggedIn();
    if (isLoggedIn) {
      _currentUser = await _sessionManager.getUserSession();
      _status = AuthStatus.success;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final request = RegisterRequestModel(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        password: password,
      );

      _currentUser = await _authRepository.register(request);
      await _sessionManager.saveUserSession(_currentUser!);
      _status = AuthStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final request = LoginRequestModel(
        email: email,
        password: password,
      );

      _currentUser = await _authRepository.login(request);
      await _sessionManager.saveUserSession(_currentUser!);
      _status = AuthStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _sessionManager.clearSession();
    _currentUser = null;
    _status = AuthStatus.initial;
    notifyListeners();
  }

  String _parseError(dynamic e) {
    if (e is ApiException) {
      return e.message;
    }
    final str = e.toString();
    if (str.startsWith('Exception: ')) {
      return str.replaceFirst('Exception: ', '');
    }
    return str;
  }

  void clearError() {
    _errorMessage = null;
    if (_status == AuthStatus.error) {
      _status = AuthStatus.initial;
    }
    notifyListeners();
  }
}
