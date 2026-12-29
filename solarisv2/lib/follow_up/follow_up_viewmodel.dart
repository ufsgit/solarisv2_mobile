import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../api/api.dart';
import '../new_booking/api_cache_ttl_5min/new_booking_cache.dart';
import '../services/token_storage.dart';
import 'follow_up_model.dart';

class FollowUpViewModel extends ChangeNotifier {
  FollowUpViewModel({
    required this.leadName,
    required this.phone,
    String initialStatus = 'Contacted',
    TokenStorage? tokenStorage,
  }) : _status = initialStatus,
       _tokenStorage = tokenStorage ?? TokenStorage.instance {
    unawaited(_loadDropdowns());
  }

  final String leadName;
  final String phone;
  final TokenStorage _tokenStorage;

  DateTime? _entryDateTime;
  bool _followUpEnabled = true;
  DateTime? _nextDate;
  TimeOfDay? _nextTime;
  bool _sendReminder = true;
  String _status;
  String? _transferStatus;
  String? _assignedTo;
  String? _branch;
  String? _department;

  DateTime? get entryDateTime => _entryDateTime;
  bool get followUpEnabled => _followUpEnabled;
  DateTime? get nextDate => _nextDate;
  TimeOfDay? get nextTime => _nextTime;
  bool get sendReminder => _sendReminder;
  String get status => _status;
  String? get transferStatus => _transferStatus;
  String? get assignedTo => _assignedTo;
  String? get branch => _branch;
  String? get department => _department;

  List<String> _statusOptions = const [
    'Contacted',
    'New',
    'Scheduled',
    'Pending',
    'Completed',
  ];
  List<String> _userOptions = const [];
  List<String> _branchOptions = const [];
  List<String> _departmentOptions = const [];

  List<String> get statusOptions => _statusOptions;
  List<String> get transferOptions => _departmentOptions.isNotEmpty
      ? _departmentOptions
      : _statusOptions;
  List<String> get userOptions => _userOptions;
  List<String> get branchOptions => _branchOptions;
  List<String> get departmentOptions => _departmentOptions;

  Future<void> _loadDropdowns() async {
    final results = await Future.wait([
      _fetchDropdownLabels('lead_status'),
      _fetchDropdownLabels('user'),
      _fetchDropdownLabels('branch'),
      _fetchDropdownLabels('department'),
    ]);
    var changed = false;
    if (results[0].isNotEmpty) {
      _statusOptions = results[0];
      changed = true;
    }
    if (results[1].isNotEmpty) {
      _userOptions = results[1];
      changed = true;
    }
    if (results[2].isNotEmpty) {
      _branchOptions = results[2];
      changed = true;
    }
    if (results[3].isNotEmpty) {
      _departmentOptions = results[3];
      changed = true;
    }
    if (changed) notifyListeners();
  }

  Future<List<String>> _fetchDropdownLabels(String type) async {
    try {
      final cacheKey = NewBookingCache.dropdownKey(type, null);
      final cached = await NewBookingCache.instance.readEntry(cacheKey);
      if (cached != null && cached.isFresh && cached.data is List) {
        final labels = (cached.data as List)
            .whereType<Map<String, dynamic>>()
            .map((e) => (e['label'] ?? e['name'] ?? '').toString().trim())
            .where((s) => s.isNotEmpty)
            .toList();
        if (labels.isNotEmpty) return labels;
      }

      final token = await _tokenStorage.getToken();
      final uri = Uri.parse(Api.dropdown).replace(
        queryParameters: {'type': type, 'limit': '50'},
      );
      final response = await http
          .get(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              if (token != null && token.isNotEmpty)
                'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return const [];
      }
      final decoded = jsonDecode(response.body);
      final list = decoded is Map<String, dynamic> && decoded['data'] is List
          ? (decoded['data'] as List).whereType<Map<String, dynamic>>().toList()
          : const <Map<String, dynamic>>[];
      if (list.isNotEmpty) {
        await NewBookingCache.instance.writeJson(cacheKey, list);
      }
      return list
          .map((e) => (e['label'] ?? e['name'] ?? '').toString().trim())
          .where((s) => s.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  void setEntryDateTime(DateTime value) {
    _entryDateTime = value;
    notifyListeners();
  }

  void setFollowUpEnabled(bool value) {
    _followUpEnabled = value;
    notifyListeners();
  }

  void setNextDate(DateTime value) {
    _nextDate = value;
    notifyListeners();
  }

  void setNextTime(TimeOfDay value) {
    _nextTime = value;
    notifyListeners();
  }

  void setSendReminder(bool value) {
    _sendReminder = value;
    notifyListeners();
  }

  void setStatus(String value) {
    _status = value;
    notifyListeners();
  }

  void setTransferStatus(String value) {
    _transferStatus = value;
    notifyListeners();
  }

  void setAssignedTo(String value) {
    _assignedTo = value;
    notifyListeners();
  }

  void setBranch(String value) {
    _branch = value;
    notifyListeners();
  }

  void setDepartment(String value) {
    _department = value;
    notifyListeners();
  }

  FollowUpModel buildFollowUp({required String remarks}) {
    String? formattedTime;
    if (_nextTime != null) {
      final h = _nextTime!.hour % 12 == 0 ? 12 : _nextTime!.hour % 12;
      final m = _nextTime!.minute.toString().padLeft(2, '0');
      final p = _nextTime!.hour >= 12 ? 'PM' : 'AM';
      formattedTime = '${h.toString().padLeft(2, '0')}:$m $p';
    }

    return FollowUpModel(
      leadName: leadName,
      phone: phone,
      entryDateTime: _entryDateTime,
      followUpEnabled: _followUpEnabled,
      nextDate: _nextDate,
      nextTimeFormatted: formattedTime,
      sendReminder: _sendReminder,
      status: _status,
      transferStatus: _transferStatus,
      assignedTo: _assignedTo,
      branch: _branch,
      department: _department,
      remarks: remarks.trim(),
    );
  }
}
