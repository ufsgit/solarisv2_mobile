import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CachedEntry {
  const CachedEntry({required this.data, required this.isFresh});

  final dynamic data;
  final bool isFresh;
}

/// Persistent + in-memory JSON cache with TTL for New Booking metadata.
class NewBookingCache {
  NewBookingCache._();

  static final NewBookingCache instance = NewBookingCache._();
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const Duration defaultTtl = Duration(minutes: 5);

  final Map<String, ({dynamic data, int ts})> _memory = {};

  static const String defaultEnquiryForKey = 'nb_v1_default_ef';

  static String customFieldsKey(List<String> efIds) {
    final sorted = List<String>.from(efIds)..sort();
    return 'nb_v1_cf_${sorted.join('_')}';
  }

  static String statusRuleKey(String statusName) =>
      'nb_v1_sr_${statusName.trim().toLowerCase()}';

  static String dropdownKey(String type, String? parentId) =>
      'nb_v1_dd_${type}_${parentId ?? ''}';

  Future<CachedEntry?> readEntry(
    String key, {
    Duration ttl = defaultTtl,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final mem = _memory[key];
    if (mem != null) {
      return CachedEntry(
        data: mem.data,
        isFresh: (now - mem.ts) < ttl.inMilliseconds,
      );
    }

    try {
      final raw = await _storage.read(key: key);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic> &&
          decoded.containsKey('ts') &&
          decoded.containsKey('data')) {
        final ts = (decoded['ts'] as num?)?.toInt() ?? 0;
        final data = decoded['data'];
        _memory[key] = (data: data, ts: ts);
        return CachedEntry(
          data: data,
          isFresh: (now - ts) < ttl.inMilliseconds,
        );
      }
      // Legacy un-wrapped format.
      _memory[key] = (data: decoded, ts: 0);
      return CachedEntry(data: decoded, isFresh: false);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeJson(String key, dynamic data) async {
    final ts = DateTime.now().millisecondsSinceEpoch;
    _memory[key] = (data: data, ts: ts);
    try {
      await _storage.write(
        key: key,
        value: jsonEncode({'ts': ts, 'data': data}),
      );
    } catch (_) {
      // Best-effort persistence (e.g. WebCrypto unavailable on non-HTTPS LAN).
    }
  }

  Future<void> clear() async {
    _memory.clear();
    try {
      final all = await _storage.readAll();
      for (final key in all.keys) {
        if (key.startsWith('nb_v1_')) {
          await _storage.delete(key: key);
        }
      }
    } catch (_) {
      // Best-effort cleanup.
    }
  }
}
