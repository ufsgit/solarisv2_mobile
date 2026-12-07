enum LeadPriority { low, medium, high }

extension LeadPriorityX on LeadPriority {
  String get apiName => switch (this) {
        LeadPriority.low => 'Low',
        LeadPriority.medium => 'Medium',
        LeadPriority.high => 'High',
      };
}

class NewBookingModel {
  const NewBookingModel({
    required this.name,
    this.countryCode = '+91',
    required this.phone,
    required this.email,
    required this.address,
    required this.status,
    this.statusType = 'Open',
    required this.priority,
    required this.followUpEnabled,
    this.followUpDateTime,
    this.company,
    this.branch,
    this.department,
    this.enquiryFor,
    this.assignedTo,
    this.viewers = const [],
  });

  final String name;
  final String countryCode;
  final String phone;
  final String email;
  final String address;
  final String status;
  final String statusType;
  final LeadPriority priority;
  final bool followUpEnabled;
  final DateTime? followUpDateTime;
  final String? company;
  final String? branch;
  final String? department;
  final String? enquiryFor;
  final String? assignedTo;
  final List<String> viewers;

  String? get formattedFollowUpDate {
    if (!followUpEnabled || followUpDateTime == null) return null;
    final dt = followUpDateTime!;
    final yyyy = dt.year.toString().padLeft(4, '0');
    final mm = dt.month.toString().padLeft(2, '0');
    final dd = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$yyyy-$mm-${dd}T$hh:$min';
  }

  Map<String, dynamic> toAddLeadJson() {
    final followUp = formattedFollowUpDate;
    return <String, dynamic>{
      'leadName': name,
      'countryCode': countryCode,
      'phone': phone,
      'email': email,
      'address': address,
      if (assignedTo != null && assignedTo!.isNotEmpty)
        'assignedToName': assignedTo,
      if (company != null && company!.isNotEmpty) 'companyName': company,
      if (branch != null && branch!.isNotEmpty) 'branchName': branch,
      if (department != null && department!.isNotEmpty)
        'departmentName': department,
      if (enquiryFor != null && enquiryFor!.isNotEmpty)
        'enquiryForName': enquiryFor,
      'statusName': status,
      'statusTypeName': statusType,
      'priorityName': priority.apiName,
      'followUpDate': ?followUp,
    };
  }
}
