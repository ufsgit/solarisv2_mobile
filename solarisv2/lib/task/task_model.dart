import 'package:flutter/material.dart';

class TaskItem {
  const TaskItem({
    required this.id,
    this.leadId,
    required this.leadName,
    required this.taskName,
    this.taskTypeId,
    this.taskStatusId,
    required this.statusName,
    required this.description,
    required this.taskStartDate,
    required this.taskStartDateDisplay,
    this.toUserId,
    required this.toUserName,
    required this.enquiryFor,
    this.enquiryForIds = const [],
    this.processFlowString,
    this.isFollowUp = false,
  });

  final int id;
  final int? leadId;
  final String leadName;
  final String taskName;
  final int? taskTypeId;
  final int? taskStatusId;
  final String statusName;
  final String description;
  final String taskStartDate;
  final String taskStartDateDisplay;
  final int? toUserId;
  final String toUserName;
  final List<String> enquiryFor;
  final List<int> enquiryForIds;
  final String? processFlowString;
  final bool isFollowUp;

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    final id = ((json['taskId'] ?? json['id']) as num?)?.toInt() ?? 0;
    final leadId = (json['leadId'] as num?)?.toInt();
    final leadName = (json['leadName'] ?? 'Unknown Lead').toString().trim();
    final taskName =
        (json['taskName'] ?? json['taskTypeName'] ?? 'Untitled Task')
            .toString()
            .trim();
    final statusName =
        (json['taskStatusName'] ?? json['statusName'] ?? '')
            .toString()
            .trim();
    final taskStartDate = (json['taskStartDate'] ?? '').toString().trim();
    final taskStartDateDisplay =
        (json['taskStartDateDisplay'] ?? taskStartDate).toString().trim();

    final rawEnquiry = json['enquiryFor'];
    final enquiryFor = rawEnquiry is List
        ? rawEnquiry
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : const <String>[];

    final rawEnquiryIds = json['enquiryForId'];
    final enquiryForIds = rawEnquiryIds is List
        ? rawEnquiryIds
            .map((e) => int.tryParse(e.toString()) ?? 0)
            .where((e) => e > 0)
            .toList()
        : (rawEnquiryIds is num && rawEnquiryIds.toInt() > 0)
        ? [rawEnquiryIds.toInt()]
        : const <int>[];

    final rawFlowStr = json['processFlowString']?.toString().trim();
    final hasExplicitFollowUp =
        json.containsKey('isFollowUp') ||
        json.containsKey('isFollow') ||
        json.containsKey('is_follow_up') ||
        json.containsKey('is_follow') ||
        json.containsKey('followUp');
    final rawFollowUp =
        json['isFollowUp'] ??
        json['isFollow'] ??
        json['is_follow_up'] ??
        json['is_follow'] ??
        json['followUp'];
    final isFollowUp = hasExplicitFollowUp
        ? (rawFollowUp == true ||
              rawFollowUp == 1 ||
              rawFollowUp?.toString().toLowerCase() == 'true' ||
              rawFollowUp?.toString() == '1')
        : statusName.toLowerCase().contains('follow');

    return TaskItem(
      id: id,
      leadId: leadId,
      leadName: leadName.isEmpty ? 'Unknown Lead' : leadName,
      taskName: taskName.isEmpty ? 'Untitled Task' : taskName,
      taskTypeId: (json['taskTypeId'] as num?)?.toInt(),
      taskStatusId: (json['taskStatusId'] as num?)?.toInt(),
      statusName: statusName,
      description: (json['description'] ?? '').toString().trim(),
      taskStartDate: taskStartDate,
      taskStartDateDisplay: taskStartDateDisplay,
      toUserId: (json['toUserId'] as num?)?.toInt(),
      toUserName: (json['toUserName'] ?? '').toString().trim(),
      enquiryFor: enquiryFor,
      enquiryForIds: enquiryForIds,
      processFlowString: (rawFlowStr != null && rawFlowStr.isNotEmpty)
          ? rawFlowStr
          : null,
      isFollowUp: isFollowUp,
    );
  }

  DateTime? get parsedStartDate {
    final trimmed = taskStartDate.isNotEmpty
        ? taskStartDate
        : taskStartDateDisplay;
    if (trimmed.isEmpty) return null;
    final direct = DateTime.tryParse(trimmed);
    if (direct != null) return direct;
    final slash = trimmed.split('/');
    if (slash.length == 3 && slash[2].length == 4) {
      final d = int.tryParse(slash[0]);
      final m = int.tryParse(slash[1]);
      final y = int.tryParse(slash[2]);
      if (d != null && m != null && y != null) return DateTime(y, m, d);
    }
    return null;
  }

  Color get statusColor {
    switch (statusName.toLowerCase()) {
      case 'completed':
      case 'done':
        return const Color(0xFF10B981);
      case 'in progress':
      case 'in_progress':
        return const Color(0xFF4F46E5);
      case 'overdue':
        return const Color(0xFFEF4444);
      case 'cancelled':
      case 'canceled':
        return const Color(0xFF64748B);
      case 'pending':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFF4F46E5);
    }
  }
}
