import 'package:flutter/foundation.dart';
import '../services/token_storage.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({TokenStorage? tokenStorage})
      : _tokenStorage = tokenStorage ?? TokenStorage.instance;

  final TokenStorage _tokenStorage;
  bool _isLoggingOut = false;

  bool get isLoggingOut => _isLoggingOut;

  Future<void> logout() async {
    _isLoggingOut = true;
    notifyListeners();
    try {
      await _tokenStorage.clearToken();
    } finally {
      _isLoggingOut = false;
      notifyListeners();
    }
  }
}
