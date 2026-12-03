enum LeadPriority { low, medium, high }

class NewBookingModel {
  const NewBookingModel({
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    required this.status,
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
  final String phone;
  final String email;
  final String address;
  final String status;
  final LeadPriority priority;
  final bool followUpEnabled;
  final DateTime? followUpDateTime;
  final String? company;
  final String? branch;
  final String? department;
  final String? enquiryFor;
  final String? assignedTo;
  final List<String> viewers;
}
