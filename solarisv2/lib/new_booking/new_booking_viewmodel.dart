import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../api/api.dart';
import '../services/token_storage.dart';
import 'new_booking_model.dart';

class NewBookingViewModel extends ChangeNotifier {
  NewBookingViewModel({TokenStorage? tokenStorage})
    : _tokenStorage = tokenStorage ?? TokenStorage.instance;

  final TokenStorage _tokenStorage;

  bool _contactExpanded = true;
  bool _statusExpanded = true;
  final Map<String, bool> _sectionExpanded = {};

  bool _isSaving = false;
  bool _isLoadingDefaults = false;
  bool _isLoadingCustomFields = false;
  String? _errorMessage;

  String _status = 'New';
  String _statusType = 'Open';
  StatusRule? _statusRule;
  LeadPriority _priority = LeadPriority.medium;
  DropdownOption? _priorityOption;
  DropdownOption? _sourceOption;
  String _countryCode = '+91';
  bool _followUpEnabled = false;
  DateTime? _followUpDateTime;

  DropdownOption? _company;
  DropdownOption? _branch;
  DropdownOption? _department;
  final List<DropdownOption> _enquiryFor = [];
  DropdownOption? _assignedTo;

  List<CustomFieldSection> _customSections = [];
  final Map<String, dynamic> _customFieldValues = {};

  bool get contactExpanded => _contactExpanded;
  bool get statusExpanded => _statusExpanded;
  bool isSectionExpanded(String sectionId) => _sectionExpanded[sectionId] ?? true;

  bool get isSaving => _isSaving;
  bool get isLoadingDefaults => _isLoadingDefaults;
  bool get isLoadingCustomFields => _isLoadingCustomFields;
  String? get errorMessage => _errorMessage;

  String get status => _status;
  String get statusType => _statusType;
  StatusRule? get statusRule => _statusRule;
  LeadPriority get priority => _priority;
  DropdownOption? get priorityOption => _priorityOption;
  DropdownOption? get sourceOption => _sourceOption;
  String get countryCode => _countryCode;
  bool get followUpEnabled => _followUpEnabled;
  DateTime? get followUpDateTime => _followUpDateTime;

  DropdownOption? get companyOption => _company;
  DropdownOption? get branchOption => _branch;
  DropdownOption? get departmentOption => _department;
  DropdownOption? get assignedToOption => _assignedTo;

  String? get company => _company?.name;
  String? get branch => _branch?.name;
  String? get department => _department?.name;
  List<DropdownOption> get enquiryForOptions => List.unmodifiable(_enquiryFor);
  String? get enquiryForSummary =>
      _enquiryFor.isEmpty ? null : _enquiryFor.map((e) => e.name).join(', ');
  String? get assignedTo => _assignedTo?.name;

  List<CustomFieldSection> get customSections =>
      List.unmodifiable(_customSections);
  Map<String, dynamic> get customFieldValues =>
      Map.unmodifiable(_customFieldValues);

  void toggleContactExpanded() {
    _contactExpanded = !_contactExpanded;
    notifyListeners();
  }

  void toggleStatusExpanded() {
    _statusExpanded = !_statusExpanded;
    notifyListeners();
  }

  void toggleSectionExpanded(String sectionId) {
    _sectionExpanded[sectionId] = !isSectionExpanded(sectionId);
    notifyListeners();
  }

  Future<void> init() async {
    await Future.wait([
      loadDefaultEnquiryFor(),
      checkStatusRules(_status),
    ]);
  }

  Future<Map<String, String>> _authHeaders() async {
    final token = await _tokenStorage.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> _authorizedGet(Uri uri) async {
    final headers = await _authHeaders();
    final response = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException('Request failed (${response.statusCode})', uri: uri);
    }
    if (response.body.trim().isEmpty) return null;
    return jsonDecode(response.body);
  }

  List<Map<String, dynamic>> _extractList(dynamic decoded) {
    if (decoded is List) {
      return decoded.whereType<Map<String, dynamic>>().toList();
    }
    if (decoded is Map<String, dynamic>) {
      for (final key in const ['data', 'items', 'rows', 'results', 'sections']) {
        final inner = decoded[key];
        if (inner is List) {
          return inner.whereType<Map<String, dynamic>>().toList();
        }
        if (inner is Map<String, dynamic>) {
          for (final nestedKey in const ['items', 'rows', 'data', 'list']) {
            final nested = inner[nestedKey];
            if (nested is List) {
              return nested.whereType<Map<String, dynamic>>().toList();
            }
          }
        }
      }
    }
    return const [];
  }

  Future<void> loadDefaultEnquiryFor() async {
    _isLoadingDefaults = true;
    notifyListeners();

    try {
      final uri = Uri.parse(
        Api.defaultEnquiryFor,
      ).replace(queryParameters: {'isDefault': '1'});
      final decoded = await _authorizedGet(uri);
      final items = _extractList(
        decoded,
      ).map(DropdownOption.fromJson).where((e) => e.id.isNotEmpty).toList();

      if (items.isNotEmpty) {
        _enquiryFor
          ..clear()
          ..addAll(items);
        notifyListeners();
        await loadCustomFields();
      }
    } catch (_) {
      // Non-fatal: user can still pick Enquiry For manually.
    } finally {
      _isLoadingDefaults = false;
      notifyListeners();
    }
  }

  Future<void> loadCustomFields() async {
    final ids = _enquiryFor
        .map((e) => e.id)
        .where((id) => id.isNotEmpty)
        .toList();
    if (ids.isEmpty) {
      _customSections = [];
      _customFieldValues.clear();
      notifyListeners();
      return;
    }

    _isLoadingCustomFields = true;
    notifyListeners();

    try {
      final uri = Uri.parse(Api.leadCustomFields).replace(
        queryParameters: {'efIds': ids.join(','), 'isCreate': '1'},
      );
      final decoded = await _authorizedGet(uri);
      final sections = _extractList(decoded)
          .map(CustomFieldSection.fromJson)
          .where((s) => s.fields.isNotEmpty)
          .toList()
        ..sort((a, b) => a.sectionSortOrder.compareTo(b.sectionSortOrder));

      _customSections = sections;
      final validNames = sections
          .expand((s) => s.fields)
          .where((f) => !f.isSystemField)
          .map((f) => f.fieldName)
          .toSet();
      _customFieldValues.removeWhere((key, _) => !validNames.contains(key));
    } catch (_) {
      _customSections = [];
    } finally {
      _isLoadingCustomFields = false;
      notifyListeners();
    }
  }

  Future<List<DropdownOption>> fetchDropdownOptions({
    required String type,
    String? parentId,
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    final params = <String, String>{
      'type': type,
      'page': page.toString(),
      'limit': limit.toString(),
      if (parentId != null && parentId.isNotEmpty) 'parentId': parentId,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };

    final uri = Uri.parse(Api.dropdown).replace(queryParameters: params);
    final decoded = await _authorizedGet(uri);
    return _extractList(
      decoded,
    ).map(DropdownOption.fromJson).where((o) => o.name.isNotEmpty).toList();
  }

  Future<void> checkStatusRules(String statusName) async {
    if (statusName.trim().isEmpty) return;
    try {
      final uri = Uri.parse(
        Api.statusRules,
      ).replace(queryParameters: {'search': statusName.trim()});
      final decoded = await _authorizedGet(uri);
      final items = _extractList(decoded);
      if (items.isEmpty) {
        _statusRule = null;
        notifyListeners();
        return;
      }

      final exact = items.firstWhere(
        (item) =>
            (item['name'] ?? item['statusName'] ?? '')
                .toString()
                .toLowerCase() ==
            statusName.trim().toLowerCase(),
        orElse: () => items.first,
      );
      final rule = StatusRule.fromJson(exact);
      _statusRule = rule;
      if (rule.statusTypeName != null) {
        _statusType = rule.statusTypeName!;
      }

      _followUpEnabled = rule.isFollow;
      if (!rule.isFollow) {
        _followUpDateTime = null;
      }

      if (rule.isTransfer == 0) {
        _company = null;
        _branch = null;
        _department = null;
        _assignedTo = null;
      } else if (rule.lockCompany) {
        _company = DropdownOption(
          id: rule.transferId!,
          name: rule.transferName ?? 'Company #${rule.transferId}',
        );
        _branch = null;
        _department = null;
        _assignedTo = null;
      } else if (rule.lockBranch) {
        _branch = DropdownOption(
          id: rule.transferId!,
          name: rule.transferName ?? 'Branch #${rule.transferId}',
        );
        _department = null;
        _assignedTo = null;
      } else if (rule.lockDepartment) {
        _department = DropdownOption(
          id: rule.transferId!,
          name: rule.transferName ?? 'Department #${rule.transferId}',
        );
        _assignedTo = null;
      }

      notifyListeners();
    } catch (_) {
      // Keep current state if rule lookup fails.
    }
  }

  Future<void> setStatus(DropdownOption option) async {
    _status = option.name;
    if (option.extra != null && option.extra!.isNotEmpty) {
      _statusType = option.extra!;
    }
    notifyListeners();
    await checkStatusRules(option.name);
  }

  void setPriority(LeadPriority value) {
    _priority = value;
    _priorityOption = null;
    notifyListeners();
  }

  void setPriorityOption(DropdownOption option) {
    _priorityOption = option;
    notifyListeners();
  }

  void setSourceOption(DropdownOption option) {
    _sourceOption = option;
    notifyListeners();
  }

  void setCountryCode(String code) {
    _countryCode = code;
    notifyListeners();
  }

  void setFollowUpEnabled(bool value) {
    _followUpEnabled = value;
    if (!value) _followUpDateTime = null;
    notifyListeners();
  }

  void setFollowUpDateTime(DateTime value) {
    _followUpDateTime = value;
    notifyListeners();
  }

  void setCompany(DropdownOption option) {
    if (_company?.id != option.id) {
      _branch = null;
      _department = null;
      _assignedTo = null;
    }
    _company = option;
    notifyListeners();
  }

  void setBranch(DropdownOption option) {
    if (_branch?.id != option.id) {
      _department = null;
      _assignedTo = null;
    }
    _branch = option;
    notifyListeners();
  }

  void setDepartment(DropdownOption option) {
    if (_department?.id != option.id) {
      _assignedTo = null;
    }
    _department = option;
    notifyListeners();
  }

  Future<void> setEnquiryForList(List<DropdownOption> values) async {
    _enquiryFor
      ..clear()
      ..addAll(values);
    notifyListeners();
    await loadCustomFields();
  }

  void setAssignedTo(DropdownOption option) {
    _assignedTo = option;
    notifyListeners();
  }

  void setCustomFieldValue(String fieldName, dynamic value) {
    _customFieldValues[fieldName] = value;
    notifyListeners();
  }

  NewBookingModel buildBooking({
    required String name,
    required String phone,
    required String email,
    required String address,
    String remark = '',
  }) {
    final trimmedRemark = remark.trim();
    final isRemarkVisible = _statusRule?.isRemark == true;
    final isLoss = _statusRule?.isLossStatus == true;

    return NewBookingModel(
      name: name.trim(),
      countryCode: _countryCode,
      phone: phone.trim(),
      email: email.trim(),
      address: address.trim(),
      status: _status,
      statusType: _statusType,
      sourceId: _sourceOption?.id,
      sourceName: _sourceOption?.name,
      priorityId: _priorityOption?.id,
      priorityName: _priorityOption?.name ?? _priority.apiName,
      followUpEnabled: _followUpEnabled,
      followUpDate: _followUpDateTime,
      company: _company?.name,
      companyId: _company?.id,
      branch: _branch?.name,
      branchId: _branch?.id,
      department: _department?.name,
      departmentId: _department?.id,
      enquiryForItems: List<DropdownOption>.from(_enquiryFor),
      assignedTo: _assignedTo?.name,
      assignedToId: _assignedTo?.id,
      remarks: isRemarkVisible && trimmedRemark.isNotEmpty
          ? trimmedRemark
          : null,
      lossReason: isRemarkVisible && isLoss && trimmedRemark.isNotEmpty
          ? trimmedRemark
          : null,
      customFields: Map<String, dynamic>.from(_customFieldValues),
    );
  }

  String? _validate(NewBookingModel booking) {
    if (booking.enquiryForItems.isEmpty) {
      return 'Please select Enquiry For';
    }
    if (booking.name.isEmpty) return 'Please enter lead name';
    if (!RegExp(r'^\d{10}$').hasMatch(booking.phone)) {
      return 'Phone number must be exactly 10 digits';
    }

    for (final section in _customSections) {
      for (final field in section.fields) {
        if (!field.isRequired) continue;
        switch (field.fieldName) {
          case 'lead_name':
          case 'phone':
            break; // Already validated above.
          case 'country_code':
            if (booking.countryCode.isEmpty) {
              return 'Please select ${field.fieldLabel}';
            }
          case 'email':
            if (booking.email.isEmpty) {
              return 'Please enter ${field.fieldLabel}';
            }
          case 'address':
            if (booking.address.isEmpty) {
              return 'Please enter ${field.fieldLabel}';
            }
          case 'source_name':
            if (booking.sourceName == null || booking.sourceName!.isEmpty) {
              return 'Please select ${field.fieldLabel}';
            }
          case 'priority_name':
            if (booking.priorityName.isEmpty) {
              return 'Please select ${field.fieldLabel}';
            }
          default:
            final val = _customFieldValues[field.fieldName];
            if (val == null || val.toString().trim().isEmpty) {
              return 'Please fill ${field.fieldLabel}';
            }
        }
      }
    }
    return null;
  }

  Future<NewBookingModel?> saveLead({
    required String name,
    required String phone,
    required String email,
    required String address,
    String remark = '',
  }) async {
    final booking = buildBooking(
      name: name,
      phone: phone,
      email: email,
      address: address,
      remark: remark,
    );

    final validationError = _validate(booking);
    if (validationError != null) {
      _errorMessage = validationError;
      notifyListeners();
      return null;
    }

    _errorMessage = null;
    _isSaving = true;
    notifyListeners();

    try {
      final headers = await _authHeaders();
      final response = await http
          .post(
            Uri.parse(Api.add_lead),
            headers: headers,
            body: jsonEncode(booking.toAddLeadJson()),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 408 || response.statusCode == 504) {
        _errorMessage = 'Server timeout. Please try again.';
        return null;
      }

      if (response.statusCode == 201 ||
          (response.statusCode >= 200 && response.statusCode < 300)) {
        return booking;
      }

      final decoded = response.body.trim().isNotEmpty
          ? jsonDecode(response.body)
          : null;
      String message = 'Failed to add lead (${response.statusCode})';
      if (decoded is Map<String, dynamic>) {
        message =
            decoded['message']?.toString() ??
            decoded['error']?.toString() ??
            message;
      }
      _errorMessage = message;
      return null;
    } on TimeoutException {
      _errorMessage = 'Server timeout. Please try again.';
      return null;
    } on SocketException {
      _errorMessage = 'No internet connection.';
      return null;
    } on FormatException {
      _errorMessage = 'Invalid response from server.';
      return null;
    } catch (_) {
      _errorMessage = 'Unable to add lead. Please try again.';
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
