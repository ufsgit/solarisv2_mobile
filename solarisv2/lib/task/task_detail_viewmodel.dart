import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../api/api.dart';
import '../services/token_storage.dart';
import '../widgets/calendar_dropdown.dart';
import 'task_detail_model.dart';
import 'task_model.dart';
import 'task_process_flow_model.dart';
import 'task_viewmodel.dart';

/// Identifies what triggered the latest `next-task` process flow request.
enum ProcessFlowSource { taskStatus, customFields }

/// Manages state, status rules, merged process flow, notes, and saving for [TaskDetailPage].
class TaskDetailViewModel extends ChangeNotifier {
  TaskDetailViewModel({
    required this.task,
    required this._taskViewModel,
    TokenStorage? tokenStorage,
  }) : _tokenStorage = tokenStorage ?? TokenStorage.instance,
       _initialComments = task.description.trim() {
    _comments = _initialComments;
    _statuses = List<TaskStatusOption>.from(TaskStatusOption.defaults);
    _loadStatuses();
  }

  static const int collapsedStatusLimit = 5;
  static const int _maxAutoEventHops = 5;

  final TaskItem task;
  final TaskViewModel _taskViewModel;
  final TokenStorage _tokenStorage;
  final String _initialComments;

  late List<TaskStatusOption> _statuses;
  TaskStatusOption? _selectedStatus;
  TaskStatusRule? _selectedStatusRule;
  bool _isLoadingStatusRule = false;
  DateTime? _nextFollowUpDate;
  bool _showAllStatuses = false;
  bool _showCommentsSection = true;
  bool _isSaving = false;
  bool _isLoadingFlow = false;
  int _flowRequestId = 0;
  int _statusRuleRequestId = 0;
  String? _errorMessage;
  String _comments = '';
  String _remarks = '';

  final Map<int, TaskStatusRule> _statusRuleCache = {};

  TaskProcessFlowResponse? _processFlow;
  final List<ProcessFlowCustomField> _mergedCustomFields = [];
  final Map<int, String> _selectedEventTokens = {};
  final Map<int, int> _selectedEventOptions = {};
  final Map<int, String> _customFieldValues = {};
  final Map<int, ProcessFlowDocument> _selectedDocumentOverrides = {};
  final Map<int, List<TaskDropdownOption>> _departmentUsersCache = {};
  final Set<int> _loadingDepartmentIds = {};
  final Map<int, TaskDropdownOption> _selectedNextTaskUsers = {};

  List<TaskStatusOption> get statuses => _statuses;
  TaskStatusOption? get selectedStatus => _selectedStatus;
  TaskStatusRule? get selectedStatusRule => _selectedStatusRule;
  bool get isLoadingStatusRule => _isLoadingStatusRule;
  bool get showNextDate => _selectedStatusRule?.isFollow == true;
  bool get showRemarkField => _selectedStatusRule?.isRemark == true;
  DateTime? get nextFollowUpDate => _nextFollowUpDate;
  bool get showAllStatuses => _showAllStatuses;
  bool get showCommentsSection => _showCommentsSection;
  bool get isSaving => _isSaving;
  bool get isLoadingFlow => _isLoadingFlow;
  String? get errorMessage => _errorMessage;
  String get initialComments => _initialComments;

  TaskProcessFlowResponse? get processFlow => _processFlow;
  List<ProcessFlowCustomField> get customFields =>
      List.unmodifiable(_mergedCustomFields);
  Map<int, int> get selectedEventOptions =>
      Map.unmodifiable(_selectedEventOptions);
  Map<int, String> get customFieldValues =>
      Map.unmodifiable(_customFieldValues);
  Map<int, TaskDropdownOption> get selectedNextTaskUsers =>
      Map.unmodifiable(_selectedNextTaskUsers);

  /// True while any `isEvent: 1 && isDataEntry: 1` field still awaits user input.
  bool get hasPendingEditableEvent => _mergedCustomFields.any((f) {
    if (!f.isEvent || !f.isDataEntry) return false;
    if (f.options.isNotEmpty) {
      return !_selectedEventOptions.containsKey(f.customFieldId);
    }
    return (_customFieldValues[f.customFieldId]?.trim().isEmpty ?? true);
  });

  List<ProcessFlowDocument> get effectiveDocuments {
    final docs = _processFlow?.documents ?? const <ProcessFlowDocument>[];
    return docs
        .map((doc) => _selectedDocumentOverrides[doc.processFlowDocumentId] ?? doc)
        .toList(growable: false);
  }

  List<ProcessFlowNextTask> get effectiveNextTasks {
    final next = _processFlow?.nextTasks ?? const <ProcessFlowNextTask>[];
    return next
        .map((nt) {
          final picked = _selectedNextTaskUsers[nt.flowTaskId];
          if (picked == null) return nt;
          return nt.copyWith(userId: picked.id, userName: picked.label);
        })
        .toList(growable: false);
  }

  List<TaskDropdownOption> usersForDepartment(int? departmentId) {
    if (departmentId == null || departmentId <= 0) return const [];
    return _departmentUsersCache[departmentId] ?? const [];
  }

  bool isLoadingUsersForDepartment(int? departmentId) {
    if (departmentId == null || departmentId <= 0) return false;
    return _loadingDepartmentIds.contains(departmentId);
  }

  bool get hasExtraStatuses => _statuses.length > collapsedStatusLimit;

  int get extraStatusCount =>
      (_statuses.length - collapsedStatusLimit).clamp(0, _statuses.length);

  List<TaskStatusOption> get visibleStatuses {
    if (_showAllStatuses || !hasExtraStatuses) {
      return _statuses;
    }
    return _statuses.take(collapsedStatusLimit).toList(growable: false);
  }

  String get statusSummaryText => _selectedStatus?.label ?? 'Not selected';

  bool get hasChanges {
    final statusChanged =
        (_selectedStatus?.label ?? '').trim().toLowerCase() !=
        task.statusName.trim().toLowerCase();
    final commentsChanged = _comments.trim() != _initialComments;
    final remarksChanged = showRemarkField && _remarks.trim().isNotEmpty;
    final nextDateChanged = showNextDate && _nextFollowUpDate != null;
    final flowChanged =
        _processFlow?.flow != null ||
        _customFieldValues.isNotEmpty ||
        _selectedDocumentOverrides.isNotEmpty ||
        _selectedNextTaskUsers.isNotEmpty;
    return statusChanged ||
        commentsChanged ||
        remarksChanged ||
        nextDateChanged ||
        flowChanged;
  }

  bool get canSave =>
      !_isSaving &&
      _selectedStatus != null &&
      hasChanges &&
      !hasPendingEditableEvent;

  List<TaskHistoryEntry> get historyEntries {
    final entries = <TaskHistoryEntry>[];
    if (task.statusName.isNotEmpty) {
      entries.add(
        TaskHistoryEntry(
          title: 'Current status: ${task.statusName}',
          subtitle: task.taskStartDateDisplay.isNotEmpty
              ? 'Scheduled ${formatDateDmyFromString(task.taskStartDateDisplay)}'
              : 'Status assigned',
          color: task.statusColor,
        ),
      );
    }
    if (task.toUserName.isNotEmpty) {
      entries.add(
        TaskHistoryEntry(
          title: 'Assigned to ${task.toUserName}',
          subtitle: 'Lead: ${task.leadName}',
          color: const Color(0xFF1D6FD1),
        ),
      );
    }
    if (task.description.isNotEmpty) {
      entries.add(
        TaskHistoryEntry(
          title: 'Latest notes',
          subtitle: task.description,
          color: const Color(0xFF64748B),
        ),
      );
    }
    return entries;
  }

  Future<void> _loadStatuses() async {
    try {
      final taskTypeId = task.taskTypeId;
      final fetched = (taskTypeId != null && taskTypeId > 0)
          ? await _taskViewModel.fetchTaskTypeStatuses(taskTypeId)
          : await _taskViewModel.fetchDropdown('lead_status');
      if (fetched.isEmpty) return;

      final mapped = fetched
          .map(
            (opt) => TaskStatusOption(
              id: opt.id > 0 ? opt.id : null,
              label: opt.label,
              color: TaskStatusOption.colorForLabel(opt.label),
            ),
          )
          .toList(growable: false);

      // Preserve only an explicit user selection; never auto-select from task.
      final userPicked = _selectedStatus;
      _statuses = mapped;
      _selectedStatus = userPicked == null
          ? null
          : (_matchById(mapped, userPicked.id) ??
                _matchByLabel(mapped, userPicked.label));
      notifyListeners();
    } catch (_) {
      // Keep default status options silently if status API fails.
    }
  }

  TaskStatusOption? _matchById(List<TaskStatusOption> list, int? targetId) {
    if (targetId == null || targetId <= 0) return null;
    for (final opt in list) {
      if (opt.id == targetId) return opt;
    }
    return null;
  }

  TaskStatusOption? _matchByLabel(
    List<TaskStatusOption> list,
    String targetLabel,
  ) {
    final normalized = targetLabel.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    for (final opt in list) {
      if (opt.label.trim().toLowerCase() == normalized) {
        return opt;
      }
    }
    return null;
  }

  String? _buildBaseFlowString(TaskStatusOption status) {
    if (task.processFlowString != null && task.processFlowString!.isNotEmpty) {
      return task.processFlowString;
    }
    final statusId = status.id;
    final taskTypeId = task.taskTypeId;
    final enquiryForId = task.enquiryForIds.isNotEmpty
        ? task.enquiryForIds.first
        : null;
    if (statusId == null || taskTypeId == null || enquiryForId == null) {
      return null;
    }
    return '$enquiryForId-$taskTypeId-$statusId';
  }

  String? _buildCurrentFlowString() {
    final status = _selectedStatus;
    if (status == null) return null;
    final base = _buildBaseFlowString(status);
    if (base == null || base.isEmpty) return null;
    if (_selectedEventTokens.isEmpty) return base;

    final sortedEntries = _selectedEventTokens.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final suffix = sortedEntries.map((e) => '${e.key}[${e.value}]').join('-');
    return '$base-$suffix';
  }

  void _resetProcessFlowState() {
    _flowRequestId++;
    _isLoadingFlow = false;
    _processFlow = null;
    _mergedCustomFields.clear();
    _selectedEventTokens.clear();
    _selectedEventOptions.clear();
    _customFieldValues.clear();
    _selectedDocumentOverrides.clear();
    _selectedNextTaskUsers.clear();
  }

  void selectStatus(TaskStatusOption option) {
    _statusRuleRequestId++;
    if (_selectedStatus?.label.toLowerCase() == option.label.toLowerCase()) {
      _selectedStatus = null;
      _selectedStatusRule = null;
      _isLoadingStatusRule = false;
      _nextFollowUpDate = null;
      _resetProcessFlowState();
    } else {
      _selectedStatus = option;
      _selectedStatusRule = option.id != null
          ? _statusRuleCache[option.id!]
          : null;
      _isLoadingStatusRule = false;
      _nextFollowUpDate = null;
      _resetProcessFlowState();
      if (option.id != null && option.id! > 0) {
        unawaited(_fetchStatusRule(option.id!));
      }
      unawaited(_fetchNextTaskFlow(source: ProcessFlowSource.taskStatus));
    }
    _errorMessage = null;
    notifyListeners();
  }

  void setNextFollowUpDate(DateTime value) {
    _nextFollowUpDate = value;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _fetchStatusRule(int statusId) async {
    final reqId = _statusRuleRequestId;
    if (_statusRuleCache.containsKey(statusId)) {
      if (reqId == _statusRuleRequestId && _selectedStatus?.id == statusId) {
        _selectedStatusRule = _statusRuleCache[statusId];
        notifyListeners();
      }
      return;
    }

    _isLoadingStatusRule = true;
    notifyListeners();

    try {
      final token = await _tokenStorage.getToken();
      final response = await http
          .get(
            Uri.parse(Api.statusRuleById(statusId)),
            headers: {
              'Accept': 'application/json',
              if (token != null && token.isNotEmpty)
                'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (reqId != _statusRuleRequestId) return;
      if (response.statusCode < 200 || response.statusCode >= 300) return;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return;

      final rule = TaskStatusRule.fromJson(decoded);
      _statusRuleCache[statusId] = rule;
      if (_selectedStatus?.id == statusId) {
        _selectedStatusRule = rule;
        if (!rule.isFollow) {
          _nextFollowUpDate = null;
        }
      }
    } catch (_) {
      // Keep status selectable even if rule lookup fails.
    } finally {
      if (reqId == _statusRuleRequestId) {
        _isLoadingStatusRule = false;
        notifyListeners();
      }
    }
  }

  /// Handles selecting an `isEvent` option, pruning editable/dynamic fields
  /// appended after it while keeping non-editable auto-event fields intact.
  void selectEventOption(int customFieldId, int optionId, {String? label}) {
    final existingIdx = _mergedCustomFields.indexWhere(
      (f) => f.customFieldId == customFieldId,
    );
    if (existingIdx >= 0 && existingIdx < _mergedCustomFields.length - 1) {
      final trailing = _mergedCustomFields.sublist(existingIdx + 1);
      final kept = <ProcessFlowCustomField>[];
      for (final field in trailing) {
        final isAutoEventField = field.isEvent && !field.isDataEntry;
        if (isAutoEventField) {
          kept.add(field);
        } else {
          _selectedEventTokens.remove(field.customFieldId);
          _selectedEventOptions.remove(field.customFieldId);
          _customFieldValues.remove(field.customFieldId);
        }
      }
      _mergedCustomFields
        ..removeRange(existingIdx + 1, _mergedCustomFields.length)
        ..addAll(kept);
    }

    _selectedEventOptions[customFieldId] = optionId;
    _selectedEventTokens[customFieldId] = '$optionId';
    if (label != null) {
      _customFieldValues[customFieldId] = label;
    }
    _errorMessage = null;
    notifyListeners();
    unawaited(_fetchNextTaskFlow(source: ProcessFlowSource.customFields));
  }

  void setCustomFieldValue(int customFieldId, String value) {
    _customFieldValues[customFieldId] = value;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> pickProcessFlowDocument(ProcessFlowDocument doc) async {
    try {
      final file = await FilePicker.pickFile(
        dialogTitle: 'Select ${doc.documentName}',
      );
      if (file == null) return;
      final path = (file.path?.isNotEmpty == true) ? file.path! : file.name;
      _selectedDocumentOverrides[doc.processFlowDocumentId] = doc.copyWith(
        documentPath: path,
        uploadedFileName: file.name,
      );
      _errorMessage = null;
      notifyListeners();
    } catch (_) {
      _errorMessage = 'Unable to pick document. Please try again.';
      notifyListeners();
    }
  }

  void selectNextTaskUser(int flowTaskId, TaskDropdownOption user) {
    _selectedNextTaskUsers[flowTaskId] = user;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _fetchUsersForDepartment(int departmentId) async {
    if (departmentId <= 0 ||
        _departmentUsersCache.containsKey(departmentId) ||
        _loadingDepartmentIds.contains(departmentId)) {
      return;
    }

    _loadingDepartmentIds.add(departmentId);
    notifyListeners();

    try {
      final token = await _tokenStorage.getToken();
      final uri = Uri.parse(Api.dropdown).replace(
        queryParameters: {
          'type': 'user',
          'parentId': departmentId.toString(),
          'page': '1',
          'limit': '20',
        },
      );
      final response = await http
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              if (token != null && token.isNotEmpty)
                'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode < 200 || response.statusCode >= 300) return;
      final decoded = jsonDecode(response.body);
      final rawList = decoded is Map<String, dynamic> && decoded['data'] is List
          ? (decoded['data'] as List).whereType<Map<String, dynamic>>()
          : const <Map<String, dynamic>>[];

      _departmentUsersCache[departmentId] = rawList
          .map(TaskDropdownOption.fromJson)
          .where((opt) => opt.id > 0 && opt.label.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      // Keep dropdown gracefully empty if fetch fails.
    } finally {
      _loadingDepartmentIds.remove(departmentId);
      notifyListeners();
    }
  }

  Future<void> _fetchNextTaskFlow({
    required ProcessFlowSource source,
    int autoDepth = 0,
    int? requestId,
  }) async {
    final flowString = _buildCurrentFlowString();
    if (flowString == null || flowString.isEmpty) return;

    final reqId = requestId ?? _flowRequestId;
    var didTriggerAutoHop = false;

    if (!_isLoadingFlow) {
      _isLoadingFlow = true;
      notifyListeners();
    }

    try {
      final token = await _tokenStorage.getToken();
      final uri = Uri.parse(Api.nextTaskProcessFlow).replace(
        queryParameters: {
          'processFlowString': flowString,
          if (task.leadId != null) 'leadId': task.leadId.toString(),
        },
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

      if (reqId != _flowRequestId) return;

      if (response.statusCode < 200 || response.statusCode >= 300) {
        if (kDebugMode) {
          debugPrint(
            '[next-task:${source.name}] $flowString FAILED '
            '(${response.statusCode}): ${response.body}',
          );
        }
        return;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return;
      final latest = TaskProcessFlowResponse.fromJson(decoded);

      // Merge customFields according to `source`.
      if (source == ProcessFlowSource.taskStatus) {
        _mergedCustomFields
          ..clear()
          ..addAll(latest.customFields);
        _customFieldValues.clear();
        _selectedEventOptions.clear();
        _selectedEventTokens.clear();
      } else {
        final existingIds = _mergedCustomFields
            .map((f) => f.customFieldId)
            .toSet();
        for (final field in latest.customFields) {
          if (!existingIds.contains(field.customFieldId)) {
            _mergedCustomFields.add(field);
            existingIds.add(field.customFieldId);
          }
        }
      }

      // Prefill currentOptionId for non-editable isEvent fields (whether viewOnly or hidden).
      var addedAutoToken = false;
      for (final field in latest.customFields) {
        if (field.isEvent && !field.isDataEntry) {
          final tokenVal = field.autoEventToken;
          if (tokenVal == null) continue;
          _customFieldValues.putIfAbsent(field.customFieldId, () => tokenVal);
          final segment = '${field.customFieldId}[$tokenVal]';
          if (autoDepth < _maxAutoEventHops &&
              !flowString.contains(segment) &&
              _selectedEventTokens[field.customFieldId] != tokenVal) {
            _selectedEventTokens[field.customFieldId] = tokenVal;
            addedAutoToken = true;
          }
        }
      }

      // Log every next-task response (including intermediate auto-hop calls).
      _logNextTaskDebug(source: source, flowString: flowString, resp: latest);

      // Pause auto-hop and defer nextTasks until all editable isEvent fields are answered.
      final waitingForEditableEvent = hasPendingEditableEvent;
      if (addedAutoToken && !waitingForEditableEvent) {
        didTriggerAutoHop = true;
        await _fetchNextTaskFlow(
          source: ProcessFlowSource.customFields,
          autoDepth: autoDepth + 1,
          requestId: reqId,
        );
        return;
      }

      // Commit final resolved flow, documents, and nextTasks.
      _processFlow = TaskProcessFlowResponse(
        leadId: latest.leadId,
        loginUserId: latest.loginUserId,
        requiresEventSelection: latest.requiresEventSelection,
        flow: latest.flow,
        customFields: List.unmodifiable(_mergedCustomFields),
        documents: latest.documents,
        nextTasks: latest.nextTasks,
      );

      // Prefetch users for any nextTasks requiring manual user selection.
      for (final nt in latest.nextTasks) {
        if (nt.needsUserSelection &&
            nt.departmentId != null &&
            nt.departmentId! > 0) {
          unawaited(_fetchUsersForDepartment(nt.departmentId!));
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[next-task:${source.name}] $flowString ERROR: $e');
      }
    } finally {
      if (!didTriggerAutoHop && reqId == _flowRequestId) {
        _isLoadingFlow = false;
        notifyListeners();
      }
    }
  }

  void _logNextTaskDebug({
    required ProcessFlowSource source,
    required String flowString,
    required TaskProcessFlowResponse resp,
  }) {
    if (!kDebugMode) return;
    debugPrint('[next-task:${source.name}] $flowString');
    debugPrint(
      '  requiresEventSelection: ${resp.requiresEventSelection} | '
      'flow: ${resp.flow?.toJson()}',
    );
    debugPrint('  customFields (${_mergedCustomFields.length}):');
    for (final f in _mergedCustomFields) {
      debugPrint(
        '    - customFieldId=${f.customFieldId}, name="${f.customFieldName}", '
        'isViewOnly=${f.isViewOnly}, isEvent=${f.isEvent}, '
        'isFlow=${f.isFlow}, isDataEntry=${f.isDataEntry}, '
        'isMandatory=${f.isMandatory}, optionId=${f.optionId}, '
        'optionName="${f.optionName}", currentOptionId=${f.currentOptionId}, '
        'currentValue="${f.currentValue}", '
        'value="${_customFieldValues[f.customFieldId] ?? ''}"',
      );
    }
    debugPrint('  documents: ${resp.documents.map((d) => d.toJson()).toList()}');
    debugPrint(
      '  nextTasks: ${resp.nextTasks.map((t) => t.toJson()).toList()}',
    );
  }

  void toggleShowAllStatuses() {
    _showAllStatuses = !_showAllStatuses;
    notifyListeners();
  }

  void toggleCommentsSection() {
    _showCommentsSection = !_showCommentsSection;
    notifyListeners();
  }

  void setComments(String value) {
    if (_comments == value) return;
    _comments = value;
    notifyListeners();
  }

  void setRemarks(String value) {
    if (_remarks == value) return;
    _remarks = value;
    notifyListeners();
  }

  String _composeDescription() {
    final notes = _comments.trim();
    final remarks = showRemarkField ? _remarks.trim() : '';
    if (notes.isEmpty && remarks.isEmpty) return task.description;
    if (remarks.isEmpty) return notes;
    if (notes.isEmpty) return 'Remarks: $remarks';
    return '$notes\nRemarks: $remarks';
  }

  String? _formatNextFollowUpDateYmd() {
    final dt = _nextFollowUpDate;
    if (!showNextDate || dt == null) return null;
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String? _validateProcessFlow() {
    final pf = _processFlow;
    if (pf == null) return null;
    if (pf.requiresEventSelection) {
      return 'Please select an event option to continue.';
    }
    for (final field in _mergedCustomFields) {
      if (field.isEvent && field.isDataEntry) {
        final answered = field.options.isNotEmpty
            ? _selectedEventOptions.containsKey(field.customFieldId)
            : (_customFieldValues[field.customFieldId]?.trim().isNotEmpty ??
                  false);
        if (!answered) {
          return 'Please select ${field.customFieldName} to continue.';
        }
      }
    }
    for (final field in _mergedCustomFields) {
      if (field.isDataEntry && field.isMandatory) {
        final val = _customFieldValues[field.customFieldId]?.trim() ?? '';
        if (val.isEmpty) {
          return '${field.customFieldName} is required.';
        }
      }
    }
    for (final doc in effectiveDocuments) {
      if (doc.isSelect && doc.isMandatory && !doc.hasFile) {
        return '${doc.documentName} document is required.';
      }
    }
    return null;
  }

  Future<bool> save() async {
    final status = _selectedStatus;
    if (status == null) {
      _errorMessage = 'Please select a status first.';
      notifyListeners();
      return false;
    }

    final flowError = _validateProcessFlow();
    if (flowError != null) {
      _errorMessage = flowError;
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final flow = _processFlow?.flow;
      if (flow != null) {
        final token = await _tokenStorage.getToken();
        final updates = _mergedCustomFields
            .where((f) => f.isDataEntry)
            .map(
              (f) => {
                'customFieldId': f.customFieldId,
                'value': _customFieldValues[f.customFieldId] ?? '',
              },
            )
            .toList();

        final nextDate = _formatNextFollowUpDateYmd();
        final response = await http
            .post(
              Uri.parse(Api.taskFollowUp(task.id)),
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
                if (token != null && token.isNotEmpty)
                  'Authorization': 'Bearer $token',
              },
              body: jsonEncode({
                'taskStatusId': status.id ?? task.taskStatusId,
                'taskStatusName': status.label,
                'description': _composeDescription(),
                if (showRemarkField) 'remark': _remarks.trim(),
                'nextFollowupDate': ?nextDate,
                'updateInLeadStatus': flow.updateInLeadStatus,
                'leadStatusId': flow.leadStatusId,
                'leadStatusName': flow.leadStatusName,
                'nextTasks': effectiveNextTasks.map((t) => t.toJson()).toList(),
                'customFieldUpdates': updates,
              }),
            )
            .timeout(const Duration(seconds: 15));

        if (response.statusCode < 200 || response.statusCode >= 300) {
          String message = 'Failed to save task follow-up';
          try {
            final decoded = jsonDecode(response.body);
            if (decoded is Map && decoded['message'] != null) {
              message = decoded['message'].toString();
            }
          } on FormatException {
            message = 'Failed to save task follow-up (${response.statusCode})';
          }
          _errorMessage = message;
          return false;
        }
        return true;
      }

      final err = await _taskViewModel.updateTask(
        taskId: task.id,
        taskName: task.taskName,
        taskStatusId: status.id ?? task.taskStatusId,
        taskStatusName: status.label,
        toUserId: task.toUserId,
        toUserName: task.toUserName,
        taskStartDate: _formatNextFollowUpDateYmd() ?? task.taskStartDate,
        description: _composeDescription(),
      );

      if (err != null) {
        _errorMessage = err;
        return false;
      }
      return true;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
