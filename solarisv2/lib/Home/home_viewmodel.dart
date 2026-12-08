import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../api/api.dart';
import '../services/token_storage.dart';
import 'home_model.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({TokenStorage? tokenStorage})
      : _tokenStorage = tokenStorage ?? TokenStorage.instance;

  final TokenStorage _tokenStorage;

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

  List<LeadItem> get filteredLeads {
    final q = _searchQuery.trim().toLowerCase();
    return _leads.where((lead) {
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
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(String status) {
    _statusFilter = status;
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

      if (response.statusCode == 408 || response.statusCode == 504) {
        _errorMessage = 'Server timeout. Please try again.';
        return;
      }

      final decoded = response.body.trim().isNotEmpty
          ? jsonDecode(response.body)
          : null;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (decoded is Map<String, dynamic>) {
          final rawList = decoded['data'];
          final items = rawList is List
              ? rawList
                  .whereType<Map<String, dynamic>>()
                  .map(LeadItem.fromJson)
                  .toList()
              : <LeadItem>[];

          final rawPagination = decoded['pagination'];
          if (rawPagination is Map<String, dynamic>) {
            _pagination = LeadsPagination.fromJson(rawPagination);
          } else {
            _pagination = LeadsPagination(
              page: page,
              limit: _pageLimit,
              total: items.length,
              totalPages: page,
            );
          }

          if (replace) {
            _leads
              ..clear()
              ..addAll(items);
          } else {
            _leads.addAll(items);
          }
          _errorMessage = null;
          return;
        }
      }

      String message = 'Failed to load leads (${response.statusCode})';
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
    } catch (_) {
      _errorMessage = 'Unable to load leads. Please try again.';
    }
  }
}
