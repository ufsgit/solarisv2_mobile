import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../api/api.dart';
import '../services/token_storage.dart';
import 'new_booking_model.dart';

class NewBookingViewModel extends ChangeNotifier {
  NewBookingViewModel({TokenStorage? tokenStorage})
      : _tokenStorage = tokenStorage ?? TokenStorage.instance;

  final TokenStorage _tokenStorage;
  bool _contactExpanded = true;
  bool _statusExpanded = true;
  bool _orgExpanded = true;

  bool _isSaving = false;
  String? _errorMessage;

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

  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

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
    'Solaris Energy Pvt Ltd',
    'Solaris Energy',
    'Solaris Tech',
    'GreenGrid Corp',
  ];

  static const List<String> branchOptions = [
    'Head Office',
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
    'Solar Rooftop 5kW',
    'On-Grid Solar',
    'Off-Grid Solar',
    'Hybrid System',
    'Solar Water Heater',
  ];

  static const List<String> userOptions = [
    'Admin User',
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

  Future<NewBookingModel?> saveLead({
    required String name,
    required String phone,
    required String email,
    required String address,
  }) async {
    final booking = buildBooking(
      name: name,
      phone: phone,
      email: email,
      address: address,
    );

    if (booking.name.isEmpty) {
      _errorMessage = 'Please enter lead name';
      notifyListeners();
      return null;
    }

    if (booking.phone.isEmpty) {
      _errorMessage = 'Please enter phone number';
      notifyListeners();
      return null;
    }

    _errorMessage = null;
    _isSaving = true;
    notifyListeners();

    try {
      final token = await _tokenStorage.getToken();
      final response = await http
          .post(
            Uri.parse(Api.add_lead),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              if (token != null && token.isNotEmpty)
                'Authorization': 'Bearer $token',
            },
            body: jsonEncode(booking.toAddLeadJson()),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 408 || response.statusCode == 504) {
        _errorMessage = 'Server timeout. Please try again.';
        return null;
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return booking;
      }

      final decoded = response.body.trim().isNotEmpty
          ? jsonDecode(response.body)
          : null;
      String message = 'Failed to add lead (${response.statusCode})';
      if (decoded is Map<String, dynamic>) {
        message =
            decoded['message']?.toString() ??
            decoded['error']?.toString() ??
            message;
      }
      _errorMessage = message;
      return null;
    } on TimeoutException {
      _errorMessage = 'Server timeout. Please try again.';
      return null;
    } on SocketException {
      _errorMessage = 'No internet connection.';
      return null;
    } on FormatException {
      _errorMessage = 'Invalid response from server.';
      return null;
    } catch (_) {
      _errorMessage = 'Unable to add lead. Please try again.';
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
