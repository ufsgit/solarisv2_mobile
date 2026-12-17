/// Immutable snapshot of a lead follow-up submission from [DetailedPage].
class DetailedPageModel {
  const DetailedPageModel({
    required this.leadId,
    required this.leadCode,
    required this.leadName,
    required this.phone,
    required this.enquiryFor,
    required this.status,
    required this.followUpEnabled,
    required this.priority,
    required this.assignedTo,
    this.followUpDateTime,
    this.remark = '',
  });

  final int leadId;
  final String leadCode;
  final String leadName;
  final String phone;
  final String enquiryFor;
  final String status;
  final bool followUpEnabled;
  final String priority;
  final String assignedTo;
  final DateTime? followUpDateTime;
  final String remark;
}
