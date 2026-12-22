import 'package:flutter/material.dart';

import 'dashboard_model.dart';

/// Holds dashboard state, filtering logic, and derived KPI metrics.
class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel({
    DashboardUser? user,
  }) : _user = user ?? const DashboardUser(name: 'admin');

  final DashboardUser _user;
  DashboardTab _selectedTab = DashboardTab.dashboard;
  DashboardDateFilter _dateFilter = DashboardDateFilter.allTime;
  bool _isRefreshing = false;

  DashboardUser get user => _user;
  DashboardTab get selectedTab => _selectedTab;
  DashboardDateFilter get dateFilter => _dateFilter;
  bool get isRefreshing => _isRefreshing;
  bool get hasActiveFilter => _dateFilter != DashboardDateFilter.allTime;

  List<DashboardTab> get tabs => DashboardTab.values;
  List<DashboardDateFilter> get dateFilters => DashboardDateFilter.values;

  List<DashboardStatCardModel> get stats => _statsFor(_selectedTab, _dateFilter);

  int get totalCount => stats.fold<int>(0, (sum, item) => sum + item.count);

  void selectTab(DashboardTab tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    notifyListeners();
  }

  void selectDateFilter(DashboardDateFilter filter) {
    if (_dateFilter == filter) return;
    _dateFilter = filter;
    notifyListeners();
  }

  void resetFilters() {
    if (_dateFilter == DashboardDateFilter.allTime) return;
    _dateFilter = DashboardDateFilter.allTime;
    notifyListeners();
  }

  /// Simulates refreshing dashboard stats; replace with an API call once ready.
  Future<void> refresh() async {
    if (_isRefreshing) return;
    _isRefreshing = true;
    notifyListeners();

    try {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  List<DashboardStatCardModel> _statsFor(
    DashboardTab tab,
    DashboardDateFilter filter,
  ) {
    final baseCards = switch (tab) {
      DashboardTab.dashboard => _dashboardCards,
      DashboardTab.leads => _leadsCards,
      DashboardTab.work => _workCards,
      DashboardTab.tasks => _tasksCards,
    };

    final factor = switch (filter) {
      DashboardDateFilter.allTime => 1.0,
      DashboardDateFilter.today => 0.35,
      DashboardDateFilter.thisWeek => 0.65,
      DashboardDateFilter.thisMonth => 0.85,
    };

    if (factor == 1.0) return baseCards;

    return baseCards
        .map(
          (card) => DashboardStatCardModel(
            id: card.id,
            title: card.title,
            count: (card.count * factor).round().clamp(1, card.count),
            icon: card.icon,
            backgroundColor: card.backgroundColor,
            borderColor: card.borderColor,
            iconBackgroundColor: card.iconBackgroundColor,
            accentColor: card.accentColor,
          ),
        )
        .toList(growable: false);
  }

  static const List<DashboardStatCardModel> _dashboardCards = [
    DashboardStatCardModel(
      id: 'missed_leads',
      title: 'Missed Leads',
      count: 12,
      icon: Icons.error_outline_rounded,
      backgroundColor: Color(0xFFFFF1F2),
      borderColor: Color(0xFFFAD3D8),
      iconBackgroundColor: Color(0xFFFBE0E4),
      accentColor: Color(0xFF9F1D2C),
    ),
    DashboardStatCardModel(
      id: 'followup_leads',
      title: 'Followup Leads',
      count: 8,
      icon: Icons.calendar_today_outlined,
      backgroundColor: Color(0xFFF5F0FF),
      borderColor: Color(0xFFE1D4FB),
      iconBackgroundColor: Color(0xFFEAE0FC),
      accentColor: Color(0xFF5D2EA8),
    ),
    DashboardStatCardModel(
      id: 'not_interested',
      title: 'Not Interested',
      count: 5,
      icon: Icons.block_rounded,
      backgroundColor: Color(0xFFFFF5E4),
      borderColor: Color(0xFFF5DFB8),
      iconBackgroundColor: Color(0xFFFBEAC8),
      accentColor: Color(0xFF8F4B08),
    ),
    DashboardStatCardModel(
      id: 'transferred_leads',
      title: 'Transferred Leads',
      count: 3,
      icon: Icons.swap_horiz_rounded,
      backgroundColor: Color(0xFFEAF9F4),
      borderColor: Color(0xFFC8EADF),
      iconBackgroundColor: Color(0xFFD5F1E7),
      accentColor: Color(0xFF0E6D56),
    ),
  ];

  static const List<DashboardStatCardModel> _leadsCards = [
    DashboardStatCardModel(
      id: 'new_leads',
      title: 'New Leads',
      count: 14,
      icon: Icons.person_add_alt_1_outlined,
      backgroundColor: Color(0xFFF0F4FF),
      borderColor: Color(0xFFD2DDFB),
      iconBackgroundColor: Color(0xFFE0E8FE),
      accentColor: Color(0xFF2B49A8),
    ),
    DashboardStatCardModel(
      id: 'contacted_leads',
      title: 'Contacted',
      count: 9,
      icon: Icons.call_outlined,
      backgroundColor: Color(0xFFF5F0FF),
      borderColor: Color(0xFFE1D4FB),
      iconBackgroundColor: Color(0xFFEAE0FC),
      accentColor: Color(0xFF5D2EA8),
    ),
    DashboardStatCardModel(
      id: 'qualified_leads',
      title: 'Qualified',
      count: 6,
      icon: Icons.verified_outlined,
      backgroundColor: Color(0xFFEAF9F4),
      borderColor: Color(0xFFC8EADF),
      iconBackgroundColor: Color(0xFFD5F1E7),
      accentColor: Color(0xFF0E6D56),
    ),
    DashboardStatCardModel(
      id: 'dropped_leads',
      title: 'Dropped Leads',
      count: 4,
      icon: Icons.error_outline_rounded,
      backgroundColor: Color(0xFFFFF1F2),
      borderColor: Color(0xFFFAD3D8),
      iconBackgroundColor: Color(0xFFFBE0E4),
      accentColor: Color(0xFF9F1D2C),
    ),
  ];

  static const List<DashboardStatCardModel> _workCards = [
    DashboardStatCardModel(
      id: 'site_survey',
      title: 'Site Survey',
      count: 7,
      icon: Icons.location_on_outlined,
      backgroundColor: Color(0xFFF5F0FF),
      borderColor: Color(0xFFE1D4FB),
      iconBackgroundColor: Color(0xFFEAE0FC),
      accentColor: Color(0xFF5D2EA8),
    ),
    DashboardStatCardModel(
      id: 'pending_work',
      title: 'Pending Work',
      count: 11,
      icon: Icons.pending_actions_outlined,
      backgroundColor: Color(0xFFFFF5E4),
      borderColor: Color(0xFFF5DFB8),
      iconBackgroundColor: Color(0xFFFBEAC8),
      accentColor: Color(0xFF8F4B08),
    ),
    DashboardStatCardModel(
      id: 'in_progress',
      title: 'In Progress',
      count: 6,
      icon: Icons.sync_rounded,
      backgroundColor: Color(0xFFF0F4FF),
      borderColor: Color(0xFFD2DDFB),
      iconBackgroundColor: Color(0xFFE0E8FE),
      accentColor: Color(0xFF2B49A8),
    ),
    DashboardStatCardModel(
      id: 'completed_work',
      title: 'Completed',
      count: 16,
      icon: Icons.check_circle_outline_rounded,
      backgroundColor: Color(0xFFEAF9F4),
      borderColor: Color(0xFFC8EADF),
      iconBackgroundColor: Color(0xFFD5F1E7),
      accentColor: Color(0xFF0E6D56),
    ),
  ];

  static const List<DashboardStatCardModel> _tasksCards = [
    DashboardStatCardModel(
      id: 'overdue_tasks',
      title: 'Overdue Tasks',
      count: 4,
      icon: Icons.error_outline_rounded,
      backgroundColor: Color(0xFFFFF1F2),
      borderColor: Color(0xFFFAD3D8),
      iconBackgroundColor: Color(0xFFFBE0E4),
      accentColor: Color(0xFF9F1D2C),
    ),
    DashboardStatCardModel(
      id: 'today_tasks',
      title: 'Due Today',
      count: 9,
      icon: Icons.calendar_today_outlined,
      backgroundColor: Color(0xFFF5F0FF),
      borderColor: Color(0xFFE1D4FB),
      iconBackgroundColor: Color(0xFFEAE0FC),
      accentColor: Color(0xFF5D2EA8),
    ),
    DashboardStatCardModel(
      id: 'upcoming_tasks',
      title: 'Upcoming',
      count: 12,
      icon: Icons.schedule_rounded,
      backgroundColor: Color(0xFFFFF5E4),
      borderColor: Color(0xFFF5DFB8),
      iconBackgroundColor: Color(0xFFFBEAC8),
      accentColor: Color(0xFF8F4B08),
    ),
    DashboardStatCardModel(
      id: 'done_tasks',
      title: 'Completed',
      count: 15,
      icon: Icons.task_alt_rounded,
      backgroundColor: Color(0xFFEAF9F4),
      borderColor: Color(0xFFC8EADF),
      iconBackgroundColor: Color(0xFFD5F1E7),
      accentColor: Color(0xFF0E6D56),
    ),
  ];
}
