import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../api/api.dart';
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
      final response = await http
          .post(
            Uri.parse(Api.companycode),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'companyCode': code}),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 408 || response.statusCode == 504) {
        _errorText = 'Server timeout. Please try again.';
        return null;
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

        final parsed = CompanyCodeModel.fromJson(payload);
        _verifiedCompany = CompanyCodeModel(
          companyCode: parsed.companyCode.isNotEmpty ? parsed.companyCode : code,
          companyName: parsed.companyName,
        );
        return _verifiedCompany;
      }

      String message = 'Invalid company code (${response.statusCode})';
      if (decoded is Map<String, dynamic>) {
        message =
            decoded['message']?.toString() ??
            decoded['error']?.toString() ??
            message;
      }
      _errorText = message;
      return null;
    } on TimeoutException {
      _errorText = 'Server timeout. Please try again.';
      return null;
    } on SocketException {
      _errorText = 'No internet connection.';
      return null;
    } on FormatException {
      _errorText = 'Invalid response from server.';
      return null;
    } catch (_) {
      _errorText = 'Unable to verify company code. Please try again.';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
