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
      id: _parseInt(json['id'] ?? json['leadId'] ?? json['lead_id']),
      leadCode: _firstNonEmpty([json['leadCode'], json['lead_code']]),
      leadName: _resolveLeadName(json),
      countryCode: _firstNonEmpty([json['countryCode'], json['country_code']]),
      phone: _firstNonEmpty([json['phone'], json['mobile'], json['phoneNumber']]),
      enquiryFor: (json['enquiryFor'] ?? json['enquiry_for'] ?? '').toString(),
      statusName: (json['statusName'] ?? json['status_name'] ?? '')
          .toString()
          .trim(),
      isFollow: json['isFollow'] == true || json['is_follow'] == true,
      colorHex: (json['color'] ?? json['statusColor'] ?? '').toString(),
      priority: (json['priority'] ?? json['priorityName'] ?? '').toString(),
      assignedTo: (json['assignedTo'] ?? json['assigned_to'] ?? '').toString(),
      followUpDate:
          (json['followUpDate'] ?? json['follow_up_date'] ?? '').toString(),
      dateAdded: (json['dateAdded'] ?? json['date_added'] ?? '').toString(),
      createdAt: (json['createdAt'] ?? json['created_at'] ?? '').toString(),
    );
  }
}

String _firstNonEmpty(List<dynamic> candidates) {
  for (final value in candidates) {
    if (value == null) continue;
    final text = value.toString().trim();
    if (text.isNotEmpty) return text;
  }
  return '';
}

String _resolveLeadName(Map<String, dynamic> json) {
  final direct = _firstNonEmpty([
    json['leadName'],
    json['lead_name'],
    json['LeadName'],
    json['customerName'],
    json['customer_name'],
    json['clientName'],
    json['client_name'],
    json['fullName'],
    json['full_name'],
    json['contactName'],
    json['contact_name'],
    json['name'],
  ]);
  if (direct.isNotEmpty) return direct;

  final firstName = _firstNonEmpty([json['firstName'], json['first_name']]);
  final lastName = _firstNonEmpty([json['lastName'], json['last_name']]);
  final combined = '$firstName $lastName'.trim();
  if (combined.isNotEmpty) return combined;

  // Check common nested lead/customer objects if returned by the API.
  for (final nestedKey in const ['lead', 'customer', 'client']) {
    final nested = json[nestedKey];
    if (nested is Map<String, dynamic>) {
      final nestedName = _resolveLeadName(nested);
      if (nestedName.isNotEmpty) return nestedName;
    }
  }

  return '';
}

int _parseInt(dynamic value, [int fallback = 0]) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? fallback;
  return fallback;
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
      page: _parseInt(json['page'], 1),
      limit: _parseInt(json['limit'], 10),
      total: _parseInt(json['total']),
      totalPages: _parseInt(json['totalPages'], 1),
    );
  }
}
