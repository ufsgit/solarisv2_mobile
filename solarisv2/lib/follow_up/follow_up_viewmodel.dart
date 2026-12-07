import 'package:flutter/material.dart';
import 'follow_up_model.dart';

class FollowUpViewModel extends ChangeNotifier {
  FollowUpViewModel({
    required this.leadName,
    required this.phone,
    String initialStatus = 'Contacted',
  }) : _status = initialStatus;

  final String leadName;
  final String phone;

  DateTime? _entryDateTime;
  bool _followUpEnabled = true;
  DateTime? _nextDate;
  TimeOfDay? _nextTime;
  bool _sendReminder = true;
  String _status;
  String? _transferStatus;
  String? _assignedTo;
  String? _branch;
  String? _department;

  DateTime? get entryDateTime => _entryDateTime;
  bool get followUpEnabled => _followUpEnabled;
  DateTime? get nextDate => _nextDate;
  TimeOfDay? get nextTime => _nextTime;
  bool get sendReminder => _sendReminder;
  String get status => _status;
  String? get transferStatus => _transferStatus;
  String? get assignedTo => _assignedTo;
  String? get branch => _branch;
  String? get department => _department;

  static const List<String> statusOptions = [
    'Contacted',
    'New',
    'Scheduled',
    'Pending',
    'Completed',
  ];

  static const List<String> transferOptions = [
    'Sales Team',
    'Site Survey',
    'Installation',
    'Support',
  ];

  static const List<String> userOptions = [
    'Coordinator Officer 1',
    'Sudheesh A.S',
    'Rehim',
    'Shan',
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

  void setEntryDateTime(DateTime value) {
    _entryDateTime = value;
    notifyListeners();
  }

  void setFollowUpEnabled(bool value) {
    _followUpEnabled = value;
    notifyListeners();
  }

  void setNextDate(DateTime value) {
    _nextDate = value;
    notifyListeners();
  }

  void setNextTime(TimeOfDay value) {
    _nextTime = value;
    notifyListeners();
  }

  void setSendReminder(bool value) {
    _sendReminder = value;
    notifyListeners();
  }

  void setStatus(String value) {
    _status = value;
    notifyListeners();
  }

  void setTransferStatus(String value) {
    _transferStatus = value;
    notifyListeners();
  }

  void setAssignedTo(String value) {
    _assignedTo = value;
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

  FollowUpModel buildFollowUp({required String remarks}) {
    String? formattedTime;
    if (_nextTime != null) {
      final h = _nextTime!.hour % 12 == 0 ? 12 : _nextTime!.hour % 12;
      final m = _nextTime!.minute.toString().padLeft(2, '0');
      final p = _nextTime!.hour >= 12 ? 'PM' : 'AM';
      formattedTime = '${h.toString().padLeft(2, '0')}:$m $p';
    }

    return FollowUpModel(
      leadName: leadName,
      phone: phone,
      entryDateTime: _entryDateTime,
      followUpEnabled: _followUpEnabled,
      nextDate: _nextDate,
      nextTimeFormatted: formattedTime,
      sendReminder: _sendReminder,
      status: _status,
      transferStatus: _transferStatus,
      assignedTo: _assignedTo,
      branch: _branch,
      department: _department,
      remarks: remarks.trim(),
    );
  }
}
