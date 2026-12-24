import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../api/api.dart';
import '../services/token_storage.dart';
import '../widgets/calendar_dropdown.dart';
import 'task_detail_model.dart';
import 'task_model.dart';
import 'task_process_flow_model.dart';
import 'task_viewmodel.dart';

/// Manages state, status options, process flow, notes, and saving for [TaskDetailPage].
class TaskDetailViewModel extends ChangeNotifier {
  TaskDetailViewModel({
    required this.task,
    required this._taskViewModel,
    TokenStorage? tokenStorage,
  }) : _tokenStorage = tokenStorage ?? TokenStorage.instance,
       _initialComments = task.description.trim() {
    _comments = _initialComments;
    _statuses = List<TaskStatusOption>.from(TaskStatusOption.defaults);
    _selectedStatus = _findInitialStatus(_statuses);
    _loadStatuses();
  }

  static const int collapsedStatusLimit = 5;

  final TaskItem task;
  final TaskViewModel _taskViewModel;
  final TokenStorage _tokenStorage;
  final String _initialComments;

  late List<TaskStatusOption> _statuses;
  TaskStatusOption? _selectedStatus;
  bool _showAllStatuses = false;
  bool _showCommentsSection = true;
  bool _isSaving = false;
  bool _isLoadingFlow = false;
  String? _errorMessage;
  String _comments = '';
  String _remarks = '';

  TaskProcessFlowResponse? _processFlow;
  final Map<int, int> _selectedEventOptions = {};
  final Map<int, String> _customFieldValues = {};

  List<TaskStatusOption> get statuses => _statuses;
  TaskStatusOption? get selectedStatus => _selectedStatus;
  bool get showAllStatuses => _showAllStatuses;
  bool get showCommentsSection => _showCommentsSection;
  bool get isSaving => _isSaving;
  bool get isLoadingFlow => _isLoadingFlow;
  String? get errorMessage => _errorMessage;
  String get initialComments => _initialComments;

  TaskProcessFlowResponse? get processFlow => _processFlow;
  Map<int, int> get selectedEventOptions =>
      Map.unmodifiable(_selectedEventOptions);
  Map<int, String> get customFieldValues =>
      Map.unmodifiable(_customFieldValues);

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
    final remarksChanged = _remarks.trim().isNotEmpty;
    final flowChanged =
        _processFlow?.flow != null || _customFieldValues.isNotEmpty;
    return statusChanged || commentsChanged || remarksChanged || flowChanged;
  }

  bool get canSave => !_isSaving && _selectedStatus != null && hasChanges;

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
      final fetched = await _taskViewModel.fetchDropdown('lead_status');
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

      final previousLabel = _selectedStatus?.label ?? task.statusName;
      _statuses = mapped;
      _selectedStatus = _matchByLabel(mapped, previousLabel);
      notifyListeners();
    } catch (_) {
      // Keep default status options silently if dropdown API fails.
    }
  }

  TaskStatusOption? _findInitialStatus(List<TaskStatusOption> list) {
    return _matchByLabel(list, task.statusName);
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
    if (_selectedEventOptions.isEmpty) return base;

    final sortedEntries = _selectedEventOptions.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final suffix = sortedEntries
        .map((e) => '${e.key}[${e.value}]')
        .join('-');
    return '$base-$suffix';
  }

  void selectStatus(TaskStatusOption option) {
    if (_selectedStatus?.label.toLowerCase() == option.label.toLowerCase()) {
      _selectedStatus = null;
      _processFlow = null;
      _selectedEventOptions.clear();
      _customFieldValues.clear();
    } else {
      _selectedStatus = option;
      _processFlow = null;
      _selectedEventOptions.clear();
      _customFieldValues.clear();
      unawaited(_fetchNextTaskFlow());
    }
    _errorMessage = null;
    notifyListeners();
  }

  void selectEventOption(int customFieldId, int optionId, {String? label}) {
    _selectedEventOptions[customFieldId] = optionId;
    if (label != null) {
      _customFieldValues[customFieldId] = label;
    }
    _errorMessage = null;
    notifyListeners();
    unawaited(_fetchNextTaskFlow());
  }

  void setCustomFieldValue(int customFieldId, String value) {
    _customFieldValues[customFieldId] = value;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _fetchNextTaskFlow() async {
    final flowString = _buildCurrentFlowString();
    if (flowString == null || flowString.isEmpty) return;

    _isLoadingFlow = true;
    notifyListeners();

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

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          _processFlow = TaskProcessFlowResponse.fromJson(decoded);
        }
      }
    } catch (_) {
      // Non-fatal: keep normal status save working if process flow lookup fails.
    } finally {
      _isLoadingFlow = false;
      notifyListeners();
    }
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
    final remarks = _remarks.trim();
    if (notes.isEmpty && remarks.isEmpty) return task.description;
    if (remarks.isEmpty) return notes;
    if (notes.isEmpty) return 'Remarks: $remarks';
    return '$notes\nRemarks: $remarks';
  }

  String? _validateProcessFlow() {
    final pf = _processFlow;
    if (pf == null) return null;
    if (pf.requiresEventSelection) {
      return 'Please select an event option to continue.';
    }
    for (final field in pf.customFields) {
      if (field.isDataEntry && field.isMandatory) {
        final val = _customFieldValues[field.customFieldId]?.trim() ?? '';
        if (val.isEmpty) {
          return '${field.customFieldName} is required.';
        }
      }
    }
    for (final doc in pf.documents) {
      if (doc.isSelect && doc.isMandatory) {
        if (doc.documentPath == null || doc.documentPath!.trim().isEmpty) {
          return '${doc.documentName} document is required.';
        }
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
        final updates = _processFlow!.customFields
            .where((f) => f.isDataEntry)
            .map((f) => {
                  'customFieldId': f.customFieldId,
                  'value': _customFieldValues[f.customFieldId] ?? '',
                })
            .toList();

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
                'remarks': _remarks.trim(),
                'updateInLeadStatus': flow.updateInLeadStatus,
                'leadStatusId': flow.leadStatusId,
                'leadStatusName': flow.leadStatusName,
                'nextTasks': _processFlow!.nextTasks
                    .map((t) => t.toJson())
                    .toList(),
                'customFieldUpdates': updates,
              }),
            )
            .timeout(const Duration(seconds: 15));

        if (response.statusCode < 200 || response.statusCode >= 300) {
          final decoded = jsonDecode(response.body);
          _errorMessage =
              (decoded is Map ? decoded['message'] : null)?.toString() ??
              'Failed to save task follow-up';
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
        taskStartDate: task.taskStartDate,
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
