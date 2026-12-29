import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../api/api.dart';
import '../services/session_manager.dart';
import '../services/token_storage.dart';
import 'api_cache_ttl_5min/new_booking_cache.dart';
import 'new_booking_model.dart';

class NewBookingViewModel extends ChangeNotifier {
  NewBookingViewModel({
    TokenStorage? tokenStorage,
    NewBookingCache? cache,
    http.Client? client,
  }) : _tokenStorage = tokenStorage ?? TokenStorage.instance,
       _cache = cache ?? NewBookingCache.instance,
       _client = client ?? http.Client();

  final TokenStorage _tokenStorage;
  final NewBookingCache _cache;
  final http.Client _client;

  bool _isSaving = false;
  bool _isLoadingDefaults = true;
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
  final Map<String, List<DropdownOption>> _dropdownCache = {};
  final Map<String, Future<List<DropdownOption>>> _dropdownInFlight = {};
  final Set<String> _syncedDropdownKeys = {};
  int _statusRuleRequestId = 0;

  static const List<String> _initialDropdownTypes = [
    'enquiry_for',
    'source',
    'lead_status',
    'priority',
    'country_code',
    'company',
  ];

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
  String? get assignedTo => _assignedTo?.name;

  List<CustomFieldSection> get customSections =>
      List.unmodifiable(_customSections);
  Map<String, dynamic> get customFieldValues =>
      Map.unmodifiable(_customFieldValues);

  Future<void> init() async {
    final freshness = await _hydrateFromCache();
    final hasCachedForm =
        _enquiryFor.isNotEmpty && _customSections.isNotEmpty;

    if (hasCachedForm) {
      _isLoadingDefaults = false;
      notifyListeners();
    }

    unawaited(_syncInitialDropdowns(freshness.freshDropdowns));
    if (!freshness.isStatusRuleFresh) {
      unawaited(checkStatusRules(_status, background: _statusRule != null));
    }
    if (!freshness.isFormFresh) {
      await loadDefaultEnquiryFor(background: hasCachedForm);
    } else {
      _isLoadingDefaults = false;
      notifyListeners();
    }
  }

  Future<({bool isFormFresh, bool isStatusRuleFresh, Set<String> freshDropdowns})>
      _hydrateFromCache() async {
    var changed = false;
    var isEfFresh = false;
    var isCfFresh = false;
    var isStatusFresh = false;
    final freshDropdowns = <String>{};

    final efEntry = await _cache.readEntry(
      NewBookingCache.defaultEnquiryForKey,
    );
    final efItems = _extractList(
      efEntry?.data,
    ).map(DropdownOption.fromJson).where((e) => e.id.isNotEmpty).toList();
    if (efItems.isNotEmpty) {
      _enquiryFor
        ..clear()
        ..addAll(efItems);
      isEfFresh = efEntry?.isFresh ?? false;
      changed = true;

      final ids = efItems.map((e) => e.id).toList();
      final cfEntry = await _cache.readEntry(
        NewBookingCache.customFieldsKey(ids),
      );
      final sections = _parseSections(cfEntry?.data);
      if (sections.isNotEmpty) {
        _applyCustomSections(sections);
        isCfFresh = cfEntry?.isFresh ?? false;
      }
    }

    final ruleEntry = await _cache.readEntry(
      NewBookingCache.statusRuleKey(_status),
    );
    if (ruleEntry?.data is Map<String, dynamic>) {
      _applyStatusRule(StatusRule.fromJson(ruleEntry!.data as Map<String, dynamic>));
      isStatusFresh = ruleEntry.isFresh;
      changed = true;
    }

    await Future.wait(
      _initialDropdownTypes.map((type) async {
        final entry = await _cache.readEntry(
          NewBookingCache.dropdownKey(type, null),
        );
        final items = _extractList(
          entry?.data,
        ).map(DropdownOption.fromJson).where((o) => o.name.isNotEmpty).toList();
        if (items.isNotEmpty) {
          final key = _dropdownCacheKey(type, null);
          _dropdownCache[key] = items;
          if (entry?.isFresh == true) {
            _syncedDropdownKeys.add(key);
            freshDropdowns.add(type);
          }
        }
      }),
    );

    if (changed) notifyListeners();
    return (
      isFormFresh: isEfFresh && isCfFresh,
      isStatusRuleFresh: isStatusFresh,
      freshDropdowns: freshDropdowns,
    );
  }

  Future<void> _syncInitialDropdowns(Set<String> freshDropdowns) async {
    for (final type in _initialDropdownTypes) {
      if (freshDropdowns.contains(type)) continue;
      unawaited(prefetchDropdownOptions(type: type, forceSync: true));
    }
  }

  String _dropdownCacheKey(String type, String? parentId) =>
      '$type|${parentId ?? ''}';

  List<DropdownOption>? cachedDropdownOptions(
    String type, {
    String? parentId,
  }) => _dropdownCache[_dropdownCacheKey(type, parentId)];

  Future<void> prefetchDropdownOptions({
    required String type,
    String? parentId,
    bool forceSync = false,
  }) async {
    try {
      if (forceSync) {
        await _syncDropdownFromNetwork(type: type, parentId: parentId);
      } else {
        await getDropdownOptions(type: type, parentId: parentId);
      }
    } catch (_) {
      // Non-fatal background sync.
    }
  }

  Future<List<DropdownOption>> getDropdownOptions({
    required String type,
    String? parentId,
  }) async {
    final key = _dropdownCacheKey(type, parentId);
    final memCached = _dropdownCache[key];
    if (memCached != null) {
      if (!_syncedDropdownKeys.contains(key)) {
        unawaited(prefetchDropdownOptions(
          type: type,
          parentId: parentId,
          forceSync: true,
        ));
      }
      return memCached;
    }

    final diskEntry = await _cache.readEntry(
      NewBookingCache.dropdownKey(type, parentId),
    );
    final diskItems = _extractList(
      diskEntry?.data,
    ).map(DropdownOption.fromJson).where((o) => o.name.isNotEmpty).toList();
    if (diskItems.isNotEmpty) {
      _dropdownCache[key] = diskItems;
      if (diskEntry?.isFresh == true) {
        _syncedDropdownKeys.add(key);
      } else {
        unawaited(prefetchDropdownOptions(
          type: type,
          parentId: parentId,
          forceSync: true,
        ));
      }
      return diskItems;
    }

    return _syncDropdownFromNetwork(type: type, parentId: parentId);
  }

  Future<List<DropdownOption>> _syncDropdownFromNetwork({
    required String type,
    String? parentId,
  }) {
    final key = _dropdownCacheKey(type, parentId);
    final existing = _dropdownInFlight[key];
    if (existing != null) return existing;

    final future = fetchDropdownOptions(
      type: type,
      parentId: parentId,
      page: 1,
      limit: 20,
      persistCache: true,
    ).then((items) {
      _dropdownCache[key] = items;
      _syncedDropdownKeys.add(key);
      return items;
    }).whenComplete(() {
      _dropdownInFlight.remove(key);
    });

    _dropdownInFlight[key] = future;
    return future;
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
    final response = await _client
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 401) {
      unawaited(SessionManager.handleUnauthorized());
    }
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

  List<CustomFieldSection> _parseSections(dynamic decoded) {
    return _extractList(decoded)
        .map(CustomFieldSection.fromJson)
        .where((s) => s.fields.isNotEmpty)
        .toList()
      ..sort((a, b) => a.sectionSortOrder.compareTo(b.sectionSortOrder));
  }

  void _applyCustomSections(List<CustomFieldSection> sections) {
    _customSections = sections;
    final validNames = sections
        .expand((s) => s.fields)
        .where((f) => !f.isSystemField)
        .map((f) => f.fieldName)
        .toSet();
    _customFieldValues.removeWhere((key, _) => !validNames.contains(key));
  }

  Future<void> loadDefaultEnquiryFor({bool background = false}) async {
    if (!background) {
      _isLoadingDefaults = true;
      notifyListeners();
    }

    try {
      final uri = Uri.parse(
        Api.defaultEnquiryFor,
      ).replace(queryParameters: {'isDefault': '1'});
      final decoded = await _authorizedGet(uri);
      final rawItems = _extractList(decoded);
      final items = rawItems
          .map(DropdownOption.fromJson)
          .where((e) => e.id.isNotEmpty)
          .toList();

      if (items.isNotEmpty) {
        unawaited(
          _cache.writeJson(NewBookingCache.defaultEnquiryForKey, rawItems),
        );
        _enquiryFor
          ..clear()
          ..addAll(items);
        notifyListeners();
        await loadCustomFields(background: background);
      }
    } catch (_) {
      // Non-fatal: keep cached defaults or let user pick manually.
    } finally {
      if (!background) {
        _isLoadingDefaults = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadCustomFields({bool background = false}) async {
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

    var useBackground = background;
    if (!useBackground) {
      final cfEntry = await _cache.readEntry(
        NewBookingCache.customFieldsKey(ids),
      );
      final cachedSections = _parseSections(cfEntry?.data);
      if (cachedSections.isNotEmpty) {
        _applyCustomSections(cachedSections);
        notifyListeners();
        if (cfEntry?.isFresh == true) return;
        useBackground = true;
      }
    }

    if (!useBackground) {
      _isLoadingCustomFields = true;
      notifyListeners();
    }

    try {
      final uri = Uri.parse(Api.leadCustomFields).replace(
        queryParameters: {'efIds': ids.join(','), 'isCreate': '1'},
      );
      final decoded = await _authorizedGet(uri);
      final rawSections = _extractList(decoded);
      final sections = _parseSections(rawSections);

      unawaited(
        _cache.writeJson(NewBookingCache.customFieldsKey(ids), rawSections),
      );
      _applyCustomSections(sections);
      if (useBackground) notifyListeners();
    } catch (_) {
      if (!useBackground) _customSections = [];
    } finally {
      if (!useBackground) {
        _isLoadingCustomFields = false;
        notifyListeners();
      }
    }
  }

  Future<List<DropdownOption>> fetchDropdownOptions({
    required String type,
    String? parentId,
    String? search,
    int page = 1,
    int limit = 20,
    bool persistCache = false,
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
    final rawList = _extractList(decoded);
    if (persistCache && (search == null || search.trim().isEmpty)) {
      unawaited(
        _cache.writeJson(
          NewBookingCache.dropdownKey(type, parentId),
          rawList,
        ),
      );
    }
    return rawList
        .map(DropdownOption.fromJson)
        .where((o) => o.name.isNotEmpty)
        .toList();
  }

  void _applyStatusRule(StatusRule rule) {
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
  }

  Future<void> checkStatusRules(
    String statusName, {
    bool background = false,
  }) async {
    if (statusName.trim().isEmpty) return;
    final reqId = background ? _statusRuleRequestId : ++_statusRuleRequestId;
    if (!background) {
      final ruleEntry = await _cache.readEntry(
        NewBookingCache.statusRuleKey(statusName),
      );
      if (reqId != _statusRuleRequestId) return;
      if (ruleEntry?.data is Map<String, dynamic>) {
        _applyStatusRule(
          StatusRule.fromJson(ruleEntry!.data as Map<String, dynamic>),
        );
        notifyListeners();
        if (ruleEntry.isFresh) return;
      } else {
        // Clear previous status's follow-up/transfer fields while fetching.
        _statusRule = null;
        _followUpEnabled = false;
        _followUpDateTime = null;
        _company = null;
        _branch = null;
        _department = null;
        _assignedTo = null;
        notifyListeners();
      }
    }

    try {
      final uri = Uri.parse(
        Api.statusRules,
      ).replace(queryParameters: {'search': statusName.trim()});
      final decoded = await _authorizedGet(uri);
      if (reqId != _statusRuleRequestId) return;
      final items = _extractList(decoded);
      if (items.isEmpty) {
        if (!background) {
          _statusRule = null;
          notifyListeners();
        }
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
      unawaited(
        _cache.writeJson(NewBookingCache.statusRuleKey(statusName), exact),
      );
      _applyStatusRule(StatusRule.fromJson(exact));
      notifyListeners();
    } catch (_) {
      // Non-fatal: keep cached rule if available.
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
      unawaited(prefetchDropdownOptions(type: 'branch', parentId: option.id));
    }
    _company = option;
    notifyListeners();
  }

  void setBranch(DropdownOption option) {
    if (_branch?.id != option.id) {
      _department = null;
      _assignedTo = null;
      unawaited(
        prefetchDropdownOptions(type: 'department', parentId: option.id),
      );
    }
    _branch = option;
    notifyListeners();
  }

  void setDepartment(DropdownOption option) {
    if (_department?.id != option.id) {
      _assignedTo = null;
      unawaited(prefetchDropdownOptions(type: 'user', parentId: option.id));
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
      final response = await _client
          .post(
            Uri.parse(Api.add_lead),
            headers: headers,
            body: jsonEncode(booking.toAddLeadJson()),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 401) {
        unawaited(SessionManager.handleUnauthorized());
      }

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
