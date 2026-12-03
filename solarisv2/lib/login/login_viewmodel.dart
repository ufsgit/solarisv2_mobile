import 'package:flutter/foundation.dart';
import 'login_model.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({required this.companyCode});

  final String companyCode;

  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _isLoading = false;
  String? _userError;
  String? _passwordError;
  String? _generalError;
  LoginResponse? _loginResponse;

  bool get obscurePassword => _obscurePassword;
  bool get rememberMe => _rememberMe;
  bool get isLoading => _isLoading;
  String? get userError => _userError;
  String? get passwordError => _passwordError;
  String? get generalError => _generalError;
  LoginResponse? get loginResponse => _loginResponse;

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void setRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }

  void clearUserError() {
    if (_userError != null || _generalError != null) {
      _userError = null;
      _generalError = null;
      notifyListeners();
    }
  }

  void clearPasswordError() {
    if (_passwordError != null || _generalError != null) {
      _passwordError = null;
      _generalError = null;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    final trimmedUser = username.trim();

    _userError = null;
    _passwordError = null;
    _generalError = null;
    _isLoading = true;
    notifyListeners();

    try {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      _loginResponse = LoginResponse(
        token: 'mock-token',
        userName: trimmedUser,
      );
      return true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
