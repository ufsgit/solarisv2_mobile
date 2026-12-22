import 'package:flutter/material.dart';

/// Top filter tabs displayed on the dashboard header strip.
enum DashboardTab {
  dashboard('Dashboard'),
  leads('Leads'),
  work('Work'),
  tasks('Tasks');

  const DashboardTab(this.label);

  final String label;
}

/// Date range filters available from the dashboard filter button.
enum DashboardDateFilter {
  allTime('All Time'),
  today('Today'),
  thisWeek('This Week'),
  thisMonth('This Month');

  const DashboardDateFilter(this.label);

  final String label;
}

/// Represents the signed-in user summary shown in the dashboard header pill.
class DashboardUser {
  const DashboardUser({
    required this.name,
  });

  final String name;

  String get initial {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed[0].toUpperCase();
  }
}

/// Immutable data model for a single KPI card in the dashboard grid.
class DashboardStatCardModel {
  const DashboardStatCardModel({
    required this.id,
    required this.title,
    required this.count,
    required this.icon,
    required this.backgroundColor,
    required this.borderColor,
    required this.iconBackgroundColor,
    required this.accentColor,
  });

  final String id;
  final String title;
  final int count;
  final IconData icon;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconBackgroundColor;
  final Color accentColor;

  /// Returns the share of [total] rounded to the nearest integer percentage.
  int percentageOf(int total) {
    if (total <= 0) return 0;
    return ((count / total) * 100).round();
  }

  /// Returns a normalized 0.0–1.0 progress ratio for visual bars.
  double progressOf(int total) {
    if (total <= 0) return 0;
    return (count / total).clamp(0.0, 1.0);
  }
}
