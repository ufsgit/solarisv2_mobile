import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../api/api.dart';
import '../services/session_manager.dart';
import '../services/token_storage.dart';
import 'home_model.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({TokenStorage? tokenStorage, http.Client? client})
      : _tokenStorage = tokenStorage ?? TokenStorage.instance,
        _client = client ?? http.Client();

  final TokenStorage _tokenStorage;
  final http.Client _client;

  static const int _pageLimit = 10;

  final List<LeadItem> _leads = [];
  LeadsPagination _pagination = const LeadsPagination(
    page: 1,
    limit: _pageLimit,
    total: 0,
    totalPages: 1,
  );

  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _statusFilter = 'All';

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get statusFilter => _statusFilter;
  bool get hasMore => _pagination.hasMore;

  List<String> get availableStatuses {
    final statuses = <String>{'All'};
    for (final lead in _leads) {
      if (lead.statusName.isNotEmpty) {
        statuses.add(lead.statusName);
      }
    }
    return statuses.toList();
  }

  List<LeadItem>? _filteredCache;

  List<LeadItem> get filteredLeads {
    final cached = _filteredCache;
    if (cached != null) return cached;

    final q = _searchQuery.trim().toLowerCase();
    final result = _leads.where((lead) {
      final matchesStatus =
          _statusFilter == 'All' || lead.statusName == _statusFilter;
      final matchesQuery =
          q.isEmpty ||
          lead.leadName.toLowerCase().contains(q) ||
          lead.leadCode.toLowerCase().contains(q) ||
          lead.phone.toLowerCase().contains(q) ||
          lead.enquiryFor.toLowerCase().contains(q) ||
          lead.assignedTo.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList();
    _filteredCache = result;
    return result;
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _filteredCache = null;
    notifyListeners();
  }

  void setStatusFilter(String status) {
    if (_statusFilter == status) return;
    _statusFilter = status;
    _filteredCache = null;
    notifyListeners();
  }

  Future<void> loadLeads({bool refresh = false}) async {
    if (_isLoading) return;
    if (!refresh && _leads.isNotEmpty) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _fetchPage(page: 1, replace: true);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      await _fetchPage(page: _pagination.page + 1, replace: false);
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> _fetchPage({required int page, required bool replace}) async {
    try {
      final token = await _tokenStorage.getToken();
      final uri = Uri.parse(Api.leads).replace(
        queryParameters: {
          'page': page.toString(),
          'limit': _pageLimit.toString(),
        },
      );

      final response = await _client
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              if (token != null && token.isNotEmpty)
                'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 408 || response.statusCode == 504) {
        _errorMessage = 'Server timeout. Please try again.';
        return;
      }

      dynamic decoded;
      if (response.body.trim().isNotEmpty) {
        try {
          decoded = jsonDecode(response.body);
        } on FormatException {
          decoded = null;
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (decoded == null) {
          _errorMessage = 'Invalid response from server.';
          return;
        }

        final items = _extractLeadItems(decoded);
        if (kDebugMode &&
            items.isNotEmpty &&
            items.every((item) => item.leadName.isEmpty)) {
          debugPrint('Leads API returned empty leadName. Payload: $decoded');
        }
        final rawPagination = _extractPagination(decoded);
        if (rawPagination != null) {
          _pagination = LeadsPagination.fromJson(rawPagination);
        } else {
          _pagination = LeadsPagination(
            page: page,
            limit: _pageLimit,
            total: items.length,
            totalPages: items.length < _pageLimit ? page : page + 1,
          );
        }

        if (replace) {
          _leads
            ..clear()
            ..addAll(items);
        } else {
          _leads.addAll(items);
        }
        _filteredCache = null;
        _errorMessage = null;
        return;
      }

      if (kDebugMode) {
        debugPrint(
          'Leads API failed: ${response.statusCode} $uri -> ${response.body}',
        );
      }

      if (response.statusCode == 401) {
        unawaited(SessionManager.handleUnauthorized());
      }

      String message = response.statusCode == 401
          ? 'Session expired. Please log in again.'
          : 'Failed to load leads (${response.statusCode})';
      if (decoded is Map<String, dynamic>) {
        message =
            decoded['message']?.toString() ??
            decoded['error']?.toString() ??
            message;
      }
      _errorMessage = message;
    } on TimeoutException {
      _errorMessage = 'Server timeout. Please try again.';
    } on SocketException {
      _errorMessage = 'No internet connection.';
    } on FormatException {
      _errorMessage = 'Invalid response from server.';
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Leads API unexpected error: $e');
      }
      _errorMessage = 'Unable to load leads. Please try again.';
    }
  }

  List<LeadItem> _extractLeadItems(dynamic decoded) {
    List<dynamic> rawList = const [];
    if (decoded is List) {
      rawList = decoded;
    } else if (decoded is Map<String, dynamic>) {
      final data = decoded['data'];
      if (data is List) {
        rawList = data;
      } else if (data is Map<String, dynamic>) {
        if (data['leads'] is List) {
          rawList = data['leads'] as List;
        } else if (data['items'] is List) {
          rawList = data['items'] as List;
        } else if (data['data'] is List) {
          rawList = data['data'] as List;
        }
      } else if (decoded['leads'] is List) {
        rawList = decoded['leads'] as List;
      }
    }

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(LeadItem.fromJson)
        .toList();
  }

  Map<String, dynamic>? _extractPagination(dynamic decoded) {
    if (decoded is! Map<String, dynamic>) return null;
    if (decoded['pagination'] is Map<String, dynamic>) {
      return decoded['pagination'] as Map<String, dynamic>;
    }
    final data = decoded['data'];
    if (data is Map<String, dynamic> &&
        data['pagination'] is Map<String, dynamic>) {
      return data['pagination'] as Map<String, dynamic>;
    }
    return null;
  }
}
