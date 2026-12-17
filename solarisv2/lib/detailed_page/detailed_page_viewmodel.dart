import 'package:flutter/material.dart';
import '../Home/home_model.dart';
import '../theme/app_theme.dart';
import 'detailed_page_model.dart';

/// ViewModel managing state and actions for [DetailedPage].
class DetailedPageViewModel extends ChangeNotifier {
  DetailedPageViewModel({required this.lead})
    : _status = lead.statusName.isNotEmpty ? lead.statusName : 'New',
      _followUpEnabled = lead.isFollow,
      _priority = lead.priority.isNotEmpty ? lead.priority : 'Medium',
      _assignedTo = lead.assignedTo.isNotEmpty
          ? lead.assignedTo
          : 'Unassigned',
      _followUpDateTime = DateTime.tryParse(lead.followUpDate);

  final LeadItem lead;

  String _status;
  bool _followUpEnabled;
  String _priority;
  String _assignedTo;
  DateTime? _followUpDateTime;
  bool _isSaving = false;

  String get status => _status;
  bool get followUpEnabled => _followUpEnabled;
  String get priority => _priority;
  String get assignedTo => _assignedTo;
  DateTime? get followUpDateTime => _followUpDateTime;
  bool get isSaving => _isSaving;

  static const List<String> statusOptions = [
    'New',
    'Contacted',
    'Follow-up',
    'Interested',
    'Scheduled',
    'Pending',
    'Completed',
  ];

  static const List<String> priorityOptions = ['High', 'Medium', 'Low'];

  static const List<String> assignedToOptions = [
    'Admin User',
    'Coordinator Officer 1',
    'Sudheesh A.S',
    'Rehim',
    'Shan',
  ];

  Color get statusColor =>
      _status == lead.statusName ? lead.statusColor : AppColors.primary;

  Color get priorityColor {
    switch (_priority.toLowerCase()) {
      case 'high':
        return const Color(0xFFF59E0B);
      case 'low':
        return const Color(0xFF10B981);
      default:
        return AppColors.primary;
    }
  }

  void setStatus(String value) {
    if (_status == value) return;
    _status = value;
    notifyListeners();
  }

  void setFollowUpEnabled(bool value) {
    if (_followUpEnabled == value) return;
    _followUpEnabled = value;
    notifyListeners();
  }

  void setPriority(String value) {
    if (_priority == value) return;
    _priority = value;
    notifyListeners();
  }

  void setAssignedTo(String value) {
    if (_assignedTo == value) return;
    _assignedTo = value;
    notifyListeners();
  }

  void setFollowUpDateTime(DateTime value) {
    _followUpDateTime = value;
    notifyListeners();
  }

  Future<DetailedPageModel> saveFollowUp({required String remark}) async {
    _isSaving = true;
    notifyListeners();
    try {
      return DetailedPageModel(
        leadId: lead.id,
        leadCode: lead.leadCode,
        leadName: lead.leadName,
        phone: lead.fullPhone,
        enquiryFor: lead.enquiryFor,
        status: _status,
        followUpEnabled: _followUpEnabled,
        priority: _priority,
        assignedTo: _assignedTo,
        followUpDateTime: _followUpEnabled ? _followUpDateTime : null,
        remark: remark.trim(),
      );
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
