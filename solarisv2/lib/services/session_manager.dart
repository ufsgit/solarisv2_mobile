import 'package:flutter/material.dart';

import '../company_code/company_code_page.dart';
import '../new_booking/api_cache_ttl_5min/new_booking_cache.dart';
import 'token_storage.dart';

/// Global navigator key and session expiry handler for 401 responses.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class SessionManager {
  SessionManager._();

  static bool _isHandlingUnauthorized = false;

  static Future<void> handleUnauthorized() async {
    if (_isHandlingUnauthorized) return;
    _isHandlingUnauthorized = true;
    try {
      await TokenStorage.instance.clearToken();
      await NewBookingCache.instance.clear();
      final nav = appNavigatorKey.currentState;
      if (nav != null) {
        nav.pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const CompanyCodePage()),
          (_) => false,
        );
      }
    } finally {
      _isHandlingUnauthorized = false;
    }
  }
}
