import 'package:flutter/foundation.dart';
import 'company_code_model.dart';

class CompanyCodeViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorText;
  CompanyCodeModel? _verifiedCompany;

  bool get isLoading => _isLoading;
  String? get errorText => _errorText;
  CompanyCodeModel? get verifiedCompany => _verifiedCompany;

  void clearError() {
    if (_errorText != null) {
      _errorText = null;
      notifyListeners();
    }
  }

  Future<CompanyCodeModel?> verifyCompanyCode(String rawCode) async {
    final code = rawCode.trim();
    if (code.isEmpty) {
      _errorText = 'Please enter a company code';
      notifyListeners();
      return null;
    }

    _errorText = null;
    _isLoading = true;
    notifyListeners();

    try {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      _verifiedCompany = CompanyCodeModel(companyCode: code);
      return _verifiedCompany;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
