import 'package:flutter/foundation.dart';

import 'task_viewmodel.dart';

/// Manages dropdown loading, form state, validation, and submit for [CreateTaskPage].
class CreateTaskViewModel extends ChangeNotifier {
  CreateTaskViewModel({
    required this._taskViewModel,
    this.leadId,
    this.leadName,
  }) {
    _loadTaskTypes();
  }

  final TaskViewModel _taskViewModel;
  final int? leadId;
  final String? leadName;

  List<TaskDropdownOption> _taskTypes = const [];
  List<TaskDropdownOption> _statuses = const [];
  List<TaskDropdownOption> _users = const [];

  TaskDropdownOption? _selectedTaskType;
  TaskDropdownOption? _selectedStatus;
  TaskDropdownOption? _selectedUser;
  DateTime _startDate = DateTime.now();
  String _description = '';

  bool _isLoadingOptions = false;
  bool _isLoadingStatuses = false;
  bool _isLoadingUsers = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<TaskDropdownOption> get taskTypes => _taskTypes;
  List<TaskDropdownOption> get statuses => _statuses;
  List<TaskDropdownOption> get users => _users;

  TaskDropdownOption? get selectedTaskType => _selectedTaskType;
  TaskDropdownOption? get selectedStatus => _selectedStatus;
  TaskDropdownOption? get selectedUser => _selectedUser;
  DateTime get startDate => _startDate;
  String get description => _description;

  bool get isLoadingOptions => _isLoadingOptions;
  bool get isLoadingStatuses => _isLoadingStatuses;
  bool get isLoadingUsers => _isLoadingUsers;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String get formattedStartDate {
    final day = _startDate.day.toString().padLeft(2, '0');
    final month = _months[_startDate.month - 1];
    return '$day $month ${_startDate.year}';
  }

  String get _apiStartDate {
    final y = _startDate.year.toString().padLeft(4, '0');
    final m = _startDate.month.toString().padLeft(2, '0');
    final d = _startDate.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// On screen open, fetch ONLY task types (never statuses, users, or leads).
  Future<void> _loadTaskTypes() async {
    _isLoadingOptions = true;
    notifyListeners();
    try {
      _taskTypes = await _taskViewModel.fetchDropdown(
        'task_type',
        page: 1,
        limit: 20,
      );
    } finally {
      _isLoadingOptions = false;
      notifyListeners();
    }
  }

  /// Once the user selects a task type, fetch task statuses and users.
  Future<void> selectTaskType(TaskDropdownOption? option) async {
    if (_selectedTaskType?.id == option?.id) return;
    _selectedTaskType = option;
    _selectedStatus = null;
    _selectedUser = null;
    _errorMessage = null;

    if (option == null) {
      _statuses = const [];
      _users = const [];
      notifyListeners();
      return;
    }

    if (_statuses.isNotEmpty && _users.isNotEmpty) {
      notifyListeners();
      return;
    }

    _isLoadingStatuses = true;
    _isLoadingUsers = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _taskViewModel.fetchDropdown('task_status', page: 1, limit: 20),
        _taskViewModel.fetchDropdown('user', page: 1, limit: 20),
      ]);
      _statuses = results[0];
      _users = results[1];
    } finally {
      _isLoadingStatuses = false;
      _isLoadingUsers = false;
      notifyListeners();
    }
  }

  void selectStatus(TaskDropdownOption? option) {
    _selectedStatus = option;
    _errorMessage = null;
    notifyListeners();
  }

  void selectUser(TaskDropdownOption? option) {
    _selectedUser = option;
    _errorMessage = null;
    notifyListeners();
  }

  void setStartDate(DateTime date) {
    _startDate = date;
    notifyListeners();
  }

  void setDescription(String value) {
    _description = value;
  }

  Future<bool> submit() async {
    final taskType = _selectedTaskType;
    if (taskType == null) {
      _errorMessage = 'Please select a task type.';
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final err = await _taskViewModel.createTask(
        taskName: taskType.label,
        taskTypeId: taskType.id > 0 ? taskType.id : null,
        taskStatusId: _selectedStatus?.id,
        taskStatusName: _selectedStatus?.label,
        toUserId: _selectedUser?.id,
        toUserName: _selectedUser?.label,
        taskStartDate: _apiStartDate,
        description: _description.trim(),
        leadId: (leadId != null && leadId! > 0) ? leadId : null,
        leadName: leadName,
      );

      if (err != null) {
        _errorMessage = err;
        return false;
      }
      return true;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
