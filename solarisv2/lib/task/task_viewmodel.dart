import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../api/api.dart';
import '../services/session_manager.dart';
import '../services/token_storage.dart';
import 'task_model.dart';

enum TaskDateFilter { allDates, today, thisWeek, custom }

class TaskDropdownOption {
  const TaskDropdownOption({required this.id, required this.label});

  final int id;
  final String label;

  factory TaskDropdownOption.fromJson(Map<String, dynamic> json) {
    return TaskDropdownOption(
      id: (json['id'] as num?)?.toInt() ?? 0,
      label: (json['label'] ?? json['name'] ?? '').toString().trim(),
    );
  }
}

class TaskViewModel extends ChangeNotifier {
  TaskViewModel({TokenStorage? tokenStorage, http.Client? client})
    : _tokenStorage = tokenStorage ?? TokenStorage.instance,
      _client = client ?? http.Client();

  final TokenStorage _tokenStorage;
  final http.Client _client;

  static const List<String> _fallbackStatuses = [
    'All',
    'Pending',
    'In Progress',
    'Completed',
    'Overdue',
    'Cancelled',
  ];

  final List<TaskItem> _tasks = [];
  final Map<String, List<TaskDropdownOption>> _dropdownCache = {};
  final Map<int, List<TaskDropdownOption>> _taskTypeStatusCache = {};
  List<TaskDropdownOption>? _leadOptionsCache;
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _statusFilter = 'All';
  TaskDateFilter _dateFilter = TaskDateFilter.allDates;
  DateTime? _customDate;

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get statusFilter => _statusFilter;
  TaskDateFilter get dateFilter => _dateFilter;
  DateTime? get customDate => _customDate;

  List<String> get availableStatuses {
    if (_tasks.isEmpty) return _fallbackStatuses;
    final set = <String>{'All'};
    for (final t in _tasks) {
      if (t.statusName.isNotEmpty) set.add(t.statusName);
    }
    return set.toList();
  }

  List<TaskItem> get filteredTasks {
    final q = _searchQuery.trim().toLowerCase();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekEnd = today.add(const Duration(days: 7));

    return _tasks.where((task) {
      final matchesStatus =
          _statusFilter == 'All' ||
          task.statusName.toLowerCase() == _statusFilter.toLowerCase();
      final matchesQuery =
          q.isEmpty ||
          task.leadName.toLowerCase().contains(q) ||
          task.taskName.toLowerCase().contains(q) ||
          task.description.toLowerCase().contains(q) ||
          task.toUserName.toLowerCase().contains(q) ||
          task.statusName.toLowerCase().contains(q);

      var matchesDate = true;
      if (_dateFilter != TaskDateFilter.allDates) {
        final dt = task.parsedStartDate;
        if (dt == null) {
          matchesDate = false;
        } else {
          final day = DateTime(dt.year, dt.month, dt.day);
          switch (_dateFilter) {
            case TaskDateFilter.today:
              matchesDate = day == today;
            case TaskDateFilter.thisWeek:
              matchesDate = !day.isBefore(today) && day.isBefore(weekEnd);
            case TaskDateFilter.custom:
              final c = _customDate;
              matchesDate =
                  c != null &&
                  day.year == c.year &&
                  day.month == c.month &&
                  day.day == c.day;
            case TaskDateFilter.allDates:
              matchesDate = true;
          }
        }
      }

      return matchesStatus && matchesQuery && matchesDate;
    }).toList();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(String status) {
    if (_statusFilter == status) return;
    _statusFilter = status;
    notifyListeners();
  }

  void setDateFilter(TaskDateFilter filter, {DateTime? customDate}) {
    _dateFilter = filter;
    _customDate = filter == TaskDateFilter.custom ? customDate : null;
    notifyListeners();
  }

  Future<Map<String, String>> _headers() async {
    final token = await _tokenStorage.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<void> loadTasks({bool refresh = false}) async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _client
          .get(Uri.parse(Api.task), headers: await _headers())
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 401) {
        unawaited(SessionManager.handleUnauthorized());
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('Failed to load tasks (${response.statusCode})');
      }

      final decoded = jsonDecode(response.body);
      final rawList = decoded is Map<String, dynamic> && decoded['data'] is List
          ? (decoded['data'] as List).whereType<Map<String, dynamic>>().toList()
          : decoded is List
          ? decoded.whereType<Map<String, dynamic>>().toList()
          : const <Map<String, dynamic>>[];

      _tasks
        ..clear()
        ..addAll(rawList.map(TaskItem.fromJson));
      unawaited(prefetchFormOptions());
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> prefetchFormOptions() async {
    for (final type in const [
      'task_type',
      'lead_status',
      'user',
      'enquiry_for',
    ]) {
      if (!_dropdownCache.containsKey(type)) {
        unawaited(fetchDropdown(type));
      }
    }
    if (_leadOptionsCache == null) {
      unawaited(fetchLeadOptions());
    }
  }

  Future<List<TaskDropdownOption>> fetchDropdown(
    String type, {
    String? search,
    int? page,
    int limit = 50,
  }) async {
    final isUnfiltered = search == null || search.trim().isEmpty;
    final cacheKey = page != null ? '${type}_p${page}_l$limit' : type;
    if (isUnfiltered && _dropdownCache.containsKey(cacheKey)) {
      return _dropdownCache[cacheKey]!;
    }

    final uri = Uri.parse(Api.dropdown).replace(
      queryParameters: {
        'type': type,
        if (page != null) 'page': page.toString(),
        'limit': limit.toString(),
        if (!isUnfiltered) 'search': search.trim(),
      },
    );
    final response = await _client
        .get(uri, headers: await _headers())
        .timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300)
      return const [];

    final decoded = jsonDecode(response.body);
    final list = decoded is Map<String, dynamic> && decoded['data'] is List
        ? (decoded['data'] as List).whereType<Map<String, dynamic>>()
        : const <Map<String, dynamic>>[];
    final result = list
        .map(TaskDropdownOption.fromJson)
        .where((o) => o.label.isNotEmpty)
        .toList();
    if (isUnfiltered && result.isNotEmpty) {
      _dropdownCache[cacheKey] = result;
    }
    return result;
  }

  /// Fetches statuses configured for a specific [taskTypeId].
  Future<List<TaskDropdownOption>> fetchTaskTypeStatuses(int taskTypeId) async {
    if (_taskTypeStatusCache.containsKey(taskTypeId)) {
      return _taskTypeStatusCache[taskTypeId]!;
    }

    final uri = Uri.parse(Api.taskTypeStatuses(taskTypeId));
    final response = await _client
        .get(uri, headers: await _headers())
        .timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300)
      return const [];

    final decoded = jsonDecode(response.body);
    final list = decoded is Map<String, dynamic> && decoded['data'] is List
        ? (decoded['data'] as List).whereType<Map<String, dynamic>>()
        : const <Map<String, dynamic>>[];
    final result = list
        .map(TaskDropdownOption.fromJson)
        .where((o) => o.label.isNotEmpty)
        .toList(growable: false);
    if (result.isNotEmpty) {
      _taskTypeStatusCache[taskTypeId] = result;
    }
    return result;
  }

  Future<List<TaskDropdownOption>> fetchLeadOptions({String? search}) async {
    final isUnfiltered = search == null || search.trim().isEmpty;
    if (isUnfiltered && _leadOptionsCache != null) {
      return _leadOptionsCache!;
    }

    final uri = Uri.parse(Api.leads).replace(
      queryParameters: {
        'page': '1',
        'limit': '30',
        if (!isUnfiltered) 'search': search.trim(),
      },
    );
    final response = await _client
        .get(uri, headers: await _headers())
        .timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300)
      return const [];

    final decoded = jsonDecode(response.body);
    List<dynamic> raw = const [];
    if (decoded is List) {
      raw = decoded;
    } else if (decoded is Map<String, dynamic>) {
      final data = decoded['data'];
      if (data is List) {
        raw = data;
      } else if (data is Map<String, dynamic> && data['leads'] is List) {
        raw = data['leads'] as List;
      } else if (decoded['leads'] is List) {
        raw = decoded['leads'] as List;
      }
    }
    final result = raw
        .whereType<Map<String, dynamic>>()
        .map(
          (j) => TaskDropdownOption(
            id: (j['id'] as num?)?.toInt() ?? 0,
            label: (j['leadName'] ?? j['name'] ?? '').toString().trim(),
          ),
        )
        .where((o) => o.id > 0 && o.label.isNotEmpty)
        .toList();
    if (isUnfiltered && result.isNotEmpty) {
      _leadOptionsCache = result;
    }
    return result;
  }

  Future<String?> createTask({
    required String taskName,
    int? taskTypeId,
    int? taskStatusId,
    String? taskStatusName,
    int? toUserId,
    String? toUserName,
    String? taskStartDate,
    String? description,
    int? leadId,
    String? leadName,
    List<int>? enquiryForId,
    List<String>? enquiryFor,
  }) async {
    _isSubmitting = true;
    notifyListeners();
    try {
      final response = await _client
          .post(
            Uri.parse(Api.task),
            headers: await _headers(),
            body: jsonEncode({
              'taskName': taskName.trim(),
              'taskTypeId': ?taskTypeId,
              'taskStatusId': ?taskStatusId,
              if (taskStatusName != null && taskStatusName.isNotEmpty)
                'taskStatusName': taskStatusName,
              'toUserId': ?toUserId,
              if (toUserName != null && toUserName.isNotEmpty)
                'toUserName': toUserName,
              if (taskStartDate != null && taskStartDate.isNotEmpty)
                'taskStartDate': taskStartDate,
              if (description != null && description.trim().isNotEmpty)
                'description': description.trim(),
              'leadId': ?leadId,
              if (leadName != null && leadName.isNotEmpty) 'leadName': leadName,
              if (enquiryForId != null && enquiryForId.isNotEmpty)
                'enquiryForId': enquiryForId,
              if (enquiryFor != null && enquiryFor.isNotEmpty)
                'enquiryFor': enquiryFor,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);
      if (response.statusCode == 401) {
        unawaited(SessionManager.handleUnauthorized());
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return (decoded is Map ? decoded['message'] : null)?.toString() ??
            'Failed to create task';
      }
      if (decoded is Map<String, dynamic> &&
          decoded['data'] is Map<String, dynamic>) {
        _tasks.insert(
          0,
          TaskItem.fromJson(decoded['data'] as Map<String, dynamic>),
        );
      }
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<String?> updateTask({
    required int taskId,
    required String taskName,
    int? taskStatusId,
    String? taskStatusName,
    int? toUserId,
    String? toUserName,
    String? taskStartDate,
    String? description,
  }) async {
    _isSubmitting = true;
    notifyListeners();
    try {
      final response = await _client
          .put(
            Uri.parse('${Api.task}/$taskId'),
            headers: await _headers(),
            body: jsonEncode({
              'taskName': taskName.trim(),
              'taskStatusId': ?taskStatusId,
              if (taskStatusName != null && taskStatusName.isNotEmpty)
                'taskStatusName': taskStatusName,
              'toUserId': ?toUserId,
              if (toUserName != null && toUserName.isNotEmpty)
                'toUserName': toUserName,
              if (taskStartDate != null && taskStartDate.isNotEmpty)
                'taskStartDate': taskStartDate,
              if (description != null) 'description': description.trim(),
            }),
          )
          .timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);
      if (response.statusCode == 401) {
        unawaited(SessionManager.handleUnauthorized());
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return (decoded is Map ? decoded['message'] : null)?.toString() ??
            'Failed to update task';
      }
      if (decoded is Map<String, dynamic> &&
          decoded['data'] is Map<String, dynamic>) {
        final updated = TaskItem.fromJson(
          decoded['data'] as Map<String, dynamic>,
        );
        final idx = _tasks.indexWhere((t) => t.id == taskId);
        if (idx >= 0) _tasks[idx] = updated;
      }
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<String?> deleteTask(int taskId) async {
    _isSubmitting = true;
    notifyListeners();
    try {
      final response = await _client
          .delete(Uri.parse('${Api.task}/$taskId'), headers: await _headers())
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 401) {
        unawaited(SessionManager.handleUnauthorized());
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final decoded = jsonDecode(response.body);
        return (decoded is Map ? decoded['message'] : null)?.toString() ??
            'Failed to delete task';
      }
      _tasks.removeWhere((t) => t.id == taskId);
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
