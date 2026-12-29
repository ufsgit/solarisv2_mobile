import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../api/api.dart';
import '../services/token_storage.dart';
import 'login_model.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({
    required this.companyCode,
    TokenStorage? tokenStorage,
    http.Client? client,
  }) : _tokenStorage = tokenStorage ?? TokenStorage.instance,
       _client = client ?? http.Client();

  final String companyCode;
  final TokenStorage _tokenStorage;
  final http.Client _client;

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
      final request = LoginRequest(
        companyCode: companyCode,
        username: trimmedUser,
        password: password,
      );

      final response = await _client
          .post(
            Uri.parse(Api.login),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(request.toJson()),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 408 || response.statusCode == 504) {
        _generalError = 'Server timeout. Please try again.';
        return false;
      }

      final decoded = response.body.trim().isNotEmpty
          ? jsonDecode(response.body)
          : null;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final payload = decoded is Map<String, dynamic>
            ? (decoded['data'] is Map<String, dynamic>
                  ? decoded['data'] as Map<String, dynamic>
                  : decoded)
            : <String, dynamic>{};

        _loginResponse = LoginResponse.fromJson(payload);
        if (_loginResponse!.token.isNotEmpty) {
          await _tokenStorage.saveToken(_loginResponse!.token);
        }
        return true;
      }

      String message = 'Login failed (${response.statusCode})';
      if (decoded is Map<String, dynamic>) {
        message =
            decoded['message']?.toString() ??
            decoded['error']?.toString() ??
            message;
      }
      _generalError = message;
      return false;
    } on TimeoutException {
      _generalError = 'Server timeout. Please try again.';
      return false;
    } on SocketException {
      _generalError = 'No internet connection.';
      return false;
    } on FormatException {
      _generalError = 'Invalid response from server.';
      return false;
    } catch (_) {
      _generalError = 'Unable to sign in. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
