class FollowUpModel {
  const FollowUpModel({
    required this.leadName,
    required this.phone,
    this.entryDateTime,
    required this.followUpEnabled,
    this.nextDate,
    this.nextTimeFormatted,
    required this.sendReminder,
    required this.status,
    this.transferStatus,
    this.assignedTo,
    this.branch,
    this.department,
    this.remarks = '',
  });

  final String leadName;
  final String phone;
  final DateTime? entryDateTime;
  final bool followUpEnabled;
  final DateTime? nextDate;
  final String? nextTimeFormatted;
  final bool sendReminder;
  final String status;
  final String? transferStatus;
  final String? assignedTo;
  final String? branch;
  final String? department;
  final String remarks;
}
