import 'package:flutter/material.dart';

/// Represents a selectable status option on the task detail screen.
class TaskStatusOption {
  const TaskStatusOption({
    this.id,
    required this.label,
    required this.color,
  });

  final int? id;
  final String label;
  final Color color;

  static Color colorForLabel(String label) {
    final normalized = label.trim().toLowerCase();
    if (normalized.contains('complete') || normalized.contains('done')) {
      return const Color(0xFF15803D);
    }
    if (normalized.contains('pending')) {
      return const Color(0xFFB45309);
    }
    if (normalized.contains('follow')) {
      return const Color(0xFF1D6FD1);
    }
    if (normalized.contains('bounce') ||
        normalized.contains('overdue') ||
        normalized.contains('cancel') ||
        normalized.contains('drop')) {
      return const Color(0xFFC23531);
    }
    if (normalized.contains('schedule') || normalized.contains('sv')) {
      return const Color(0xFF6D28D9);
    }
    if (normalized.contains('progress')) {
      return const Color(0xFF4F46E5);
    }
    return const Color(0xFF0F766E);
  }

  /// Default statuses shown before or when the status API is unavailable.
  static const List<TaskStatusOption> defaults = [
    TaskStatusOption(label: 'Completed', color: Color(0xFF15803D)),
    TaskStatusOption(label: 'Pending', color: Color(0xFFB45309)),
    TaskStatusOption(label: 'Follow Up', color: Color(0xFF1D6FD1)),
    TaskStatusOption(label: 'Bounced SV', color: Color(0xFFC23531)),
    TaskStatusOption(label: 'SV Scheduled', color: Color(0xFF6D28D9)),
    TaskStatusOption(label: 'In Progress', color: Color(0xFF4F46E5)),
    TaskStatusOption(label: 'Overdue', color: Color(0xFFDC2626)),
    TaskStatusOption(label: 'Cancelled', color: Color(0xFF64748B)),
  ];
}

/// Lightweight entry shown inside the task history bottom sheet.
class TaskHistoryEntry {
  const TaskHistoryEntry({
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final String title;
  final String subtitle;
  final Color color;
}

/// Rule flags fetched from `GET /api/web/status/:statusId` when a status is tapped.
class TaskStatusRule {
  const TaskStatusRule({
    required this.statusId,
    required this.statusName,
    required this.isFollow,
    required this.isRemark,
    this.colorHex,
  });

  final int statusId;
  final String statusName;
  final bool isFollow;
  final bool isRemark;
  final String? colorHex;

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final text = value?.toString().trim().toLowerCase() ?? '';
    return text == 'true' || text == '1';
  }

  factory TaskStatusRule.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final rawId = data['statusId'] ?? data['id'];
    final id = rawId is num
        ? rawId.toInt()
        : int.tryParse(rawId?.toString() ?? '') ?? 0;

    return TaskStatusRule(
      statusId: id,
      statusName: (data['statusName'] ?? data['name'] ?? '').toString().trim(),
      isFollow: _parseBool(data['isFollow'] ?? data['is_follow']),
      isRemark: _parseBool(data['isRemark'] ?? data['is_remark']),
      colorHex: data['color']?.toString().trim(),
    );
  }
}
