import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../widgets/calendar_dropdown.dart';
import 'task_detail_model.dart';
import 'task_model.dart';
import 'task_viewmodel.dart';

/// Manages state, status options, collapsible notes, and saving for [TaskDetailPage].
class TaskDetailViewModel extends ChangeNotifier {
  TaskDetailViewModel({
    required this.task,
    required this._taskViewModel,
  }) : _initialComments = task.description.trim() {
    _comments = _initialComments;
    _statuses = List<TaskStatusOption>.from(TaskStatusOption.defaults);
    _selectedStatus = _findInitialStatus(_statuses);
    _loadStatuses();
  }

  static const int collapsedStatusLimit = 5;

  final TaskItem task;
  final TaskViewModel _taskViewModel;
  final String _initialComments;

  late List<TaskStatusOption> _statuses;
  TaskStatusOption? _selectedStatus;
  bool _showAllStatuses = false;
  bool _showCommentsSection = true;
  bool _isSaving = false;
  String? _errorMessage;
  String _comments = '';
  String _remarks = '';

  List<TaskStatusOption> get statuses => _statuses;
  TaskStatusOption? get selectedStatus => _selectedStatus;
  bool get showAllStatuses => _showAllStatuses;
  bool get showCommentsSection => _showCommentsSection;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String get initialComments => _initialComments;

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
    return statusChanged || commentsChanged || remarksChanged;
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

  void selectStatus(TaskStatusOption option) {
    if (_selectedStatus?.label.toLowerCase() == option.label.toLowerCase()) {
      _selectedStatus = null;
    } else {
      _selectedStatus = option;
    }
    _errorMessage = null;
    notifyListeners();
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

  Future<bool> save() async {
    final status = _selectedStatus;
    if (status == null) {
      _errorMessage = 'Please select a status first.';
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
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
