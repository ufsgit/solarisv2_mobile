import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class LeadItem {
  const LeadItem({
    required this.id,
    required this.leadCode,
    required this.leadName,
    required this.countryCode,
    required this.phone,
    required this.enquiryFor,
    required this.statusName,
    required this.isFollow,
    required this.colorHex,
    required this.priority,
    required this.assignedTo,
    required this.followUpDate,
    required this.dateAdded,
    required this.createdAt,
  });

  final int id;
  final String leadCode;
  final String leadName;
  final String countryCode;
  final String phone;
  final String enquiryFor;
  final String statusName;
  final bool isFollow;
  final String colorHex;
  final String priority;
  final String assignedTo;
  final String followUpDate;
  final String dateAdded;
  final String createdAt;

  String get fullPhone =>
      countryCode.isNotEmpty ? '$countryCode $phone' : phone;

  Color get statusColor {
    final cleaned = colorHex.replaceFirst('#', '').trim();
    if (cleaned.length == 6) {
      final parsed = int.tryParse('FF$cleaned', radix: 16);
      if (parsed != null) return Color(parsed);
    }
    return AppColors.primary;
  }

  factory LeadItem.fromJson(Map<String, dynamic> json) {
    return LeadItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      leadCode: (json['leadCode'] ?? '').toString(),
      leadName: (json['leadName'] ?? '').toString(),
      countryCode: (json['countryCode'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      enquiryFor: (json['enquiryFor'] ?? '').toString(),
      statusName: (json['statusName'] ?? '').toString().trim(),
      isFollow: json['isFollow'] == true,
      colorHex: (json['color'] ?? '').toString(),
      priority: (json['priority'] ?? '').toString(),
      assignedTo: (json['assignedTo'] ?? '').toString(),
      followUpDate: (json['followUpDate'] ?? '').toString(),
      dateAdded: (json['dateAdded'] ?? '').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }
}

class LeadsPagination {
  const LeadsPagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final int page;
  final int limit;
  final int total;
  final int totalPages;

  bool get hasMore => page < totalPages;

  factory LeadsPagination.fromJson(Map<String, dynamic> json) {
    return LeadsPagination(
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 10,
      total: (json['total'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
    );
  }
}
