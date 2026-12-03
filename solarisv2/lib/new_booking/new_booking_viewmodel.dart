import 'package:flutter/foundation.dart';
import 'new_booking_model.dart';

class NewBookingViewModel extends ChangeNotifier {
  bool _contactExpanded = true;
  bool _statusExpanded = true;
  bool _orgExpanded = true;

  String _status = 'New';
  LeadPriority _priority = LeadPriority.medium;
  bool _followUpEnabled = true;
  DateTime? _followUpDateTime;

  String? _company;
  String? _branch;
  String? _department;
  String? _enquiryFor;
  String? _assignedTo;
  final List<String> _viewers = [];

  bool get contactExpanded => _contactExpanded;
  bool get statusExpanded => _statusExpanded;
  bool get orgExpanded => _orgExpanded;

  String get status => _status;
  LeadPriority get priority => _priority;
  bool get followUpEnabled => _followUpEnabled;
  DateTime? get followUpDateTime => _followUpDateTime;

  String? get company => _company;
  String? get branch => _branch;
  String? get department => _department;
  String? get enquiryFor => _enquiryFor;
  String? get assignedTo => _assignedTo;
  List<String> get viewers => List.unmodifiable(_viewers);

  static const List<String> statusOptions = [
    'New',
    'Scheduled',
    'Pending',
    'Completed',
  ];

  static const List<String> companyOptions = [
    'Solaris Energy',
    'Solaris Tech',
    'GreenGrid Corp',
  ];

  static const List<String> branchOptions = [
    'Karunagappally',
    'Chevayur',
    'Balussery',
    'Malappuram',
    'Chalakudy',
  ];

  static const List<String> departmentOptions = [
    'Sales',
    'Installation',
    'Maintenance',
    'Support',
  ];

  static const List<String> enquiryOptions = [
    'On-Grid Solar',
    'Off-Grid Solar',
    'Hybrid System',
    'Solar Water Heater',
  ];

  static const List<String> userOptions = [
    'Coordinator Officer 1',
    'Sudheesh A.S',
    'Rehim',
    'Shan',
  ];

  void toggleContactExpanded() {
    _contactExpanded = !_contactExpanded;
    notifyListeners();
  }

  void toggleStatusExpanded() {
    _statusExpanded = !_statusExpanded;
    notifyListeners();
  }

  void toggleOrgExpanded() {
    _orgExpanded = !_orgExpanded;
    notifyListeners();
  }

  void setStatus(String value) {
    _status = value;
    notifyListeners();
  }

  void setPriority(LeadPriority value) {
    _priority = value;
    notifyListeners();
  }

  void setFollowUpEnabled(bool value) {
    _followUpEnabled = value;
    notifyListeners();
  }

  void setFollowUpDateTime(DateTime value) {
    _followUpDateTime = value;
    notifyListeners();
  }

  void setCompany(String value) {
    _company = value;
    notifyListeners();
  }

  void setBranch(String value) {
    _branch = value;
    notifyListeners();
  }

  void setDepartment(String value) {
    _department = value;
    notifyListeners();
  }

  void setEnquiryFor(String value) {
    _enquiryFor = value;
    notifyListeners();
  }

  void setAssignedTo(String value) {
    _assignedTo = value;
    notifyListeners();
  }

  void addViewer(String user) {
    if (!_viewers.contains(user)) {
      _viewers.add(user);
      notifyListeners();
    }
  }

  void removeViewer(String user) {
    _viewers.remove(user);
    notifyListeners();
  }

  NewBookingModel buildBooking({
    required String name,
    required String phone,
    required String email,
    required String address,
  }) {
    return NewBookingModel(
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim(),
      address: address.trim(),
      status: _status,
      priority: _priority,
      followUpEnabled: _followUpEnabled,
      followUpDateTime: _followUpDateTime,
      company: _company,
      branch: _branch,
      department: _department,
      enquiryFor: _enquiryFor,
      assignedTo: _assignedTo,
      viewers: List<String>.from(_viewers),
    );
  }
}
