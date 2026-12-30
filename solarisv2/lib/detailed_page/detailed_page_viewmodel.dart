import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../home/home_model.dart';
import '../api/api.dart';
import '../new_booking/api_cache_ttl_5min/new_booking_cache.dart';
import '../services/token_storage.dart';
import '../task/task_model.dart';
import '../theme/app_theme.dart';
import '../widgets/calendar_dropdown.dart';
import 'detailed_page_model.dart';

/// ViewModel managing state and actions for [DetailedPage].
class DetailedPageViewModel extends ChangeNotifier {
  DetailedPageViewModel({
    required this.lead,
    LeadDetailTab initialTab = LeadDetailTab.profile,
    TokenStorage? tokenStorage,
  }) : _activeTab = initialTab,
       _tokenStorage = tokenStorage ?? TokenStorage.instance,
       _status = lead.statusName.isNotEmpty ? lead.statusName : 'lead',
       _followUpEnabled = lead.isFollow,
       _priority = lead.priority.isNotEmpty ? lead.priority : 'Medium',
       _assignedTo = lead.assignedTo.isNotEmpty
           ? lead.assignedTo
           : 'Unassigned',
       _followUpDateTime = DateTime.tryParse(lead.followUpDate) {
    _documentTypes = List<DocumentTypeOption>.from(defaultDocumentTypes);
    _selectedDocumentType = _documentTypes.first;
    _seedInitialTimeline();
    _loadTabData(initialTab);
    _loadDropdownOptions();
  }

  static const int maxFileSizeBytes = 16 * 1024 * 1024; // 16 MB

  static const List<String> supportedExtensions = [
    'pdf',
    'doc',
    'docx',
    'xls',
    'xlsx',
    'csv',
    'txt',
    'png',
    'jpg',
    'jpeg',
    'webp',
    'gif',
    'mp3',
    'wav',
    'm4a',
    'mp4',
    'mov',
    'webm',
  ];

  static const List<DocumentTypeOption> defaultDocumentTypes = [
    DocumentTypeOption(id: 1, name: 'ID Proof'),
    DocumentTypeOption(id: 2, name: 'Address Proof'),
    DocumentTypeOption(id: 3, name: 'Electricity Bill'),
    DocumentTypeOption(id: 4, name: 'Site Photo'),
    DocumentTypeOption(id: 5, name: 'Quotation'),
    DocumentTypeOption(id: 6, name: 'Agreement'),
    DocumentTypeOption(id: 7, name: 'Other'),
  ];

  List<String> _statusOptions = const [
    'New',
    'Contacted',
    'Follow-up',
    'Interested',
    'Scheduled',
    'Pending',
    'Completed',
  ];

  List<String> _priorityOptions = const ['High', 'Medium', 'Low'];

  List<String> _assignedToOptions = const [];

  List<String> get statusOptions => _statusOptions;
  List<String> get priorityOptions => _priorityOptions;
  List<String> get assignedToOptions => _assignedToOptions;

  Future<void> _loadDropdownOptions() async {
    final results = await Future.wait([
      _fetchDropdownLabels('lead_status'),
      _fetchDropdownLabels('priority'),
      _fetchDropdownLabels('user'),
    ]);
    var changed = false;
    if (results[0].isNotEmpty) {
      _statusOptions = results[0];
      changed = true;
    }
    if (results[1].isNotEmpty) {
      _priorityOptions = results[1];
      changed = true;
    }
    if (results[2].isNotEmpty) {
      _assignedToOptions = results[2];
      changed = true;
    }
    if (changed) notifyListeners();
  }

  Future<List<String>> _fetchDropdownLabels(String type) async {
    try {
      final cacheKey = NewBookingCache.dropdownKey(type, null);
      final cached = await NewBookingCache.instance.readEntry(cacheKey);
      if (cached != null && cached.isFresh && cached.data is List) {
        final labels = (cached.data as List)
            .whereType<Map<String, dynamic>>()
            .map((e) => (e['label'] ?? e['name'] ?? '').toString().trim())
            .where((s) => s.isNotEmpty)
            .toList();
        if (labels.isNotEmpty) return labels;
      }

      final token = await _tokenStorage.getToken();
      final uri = Uri.parse(Api.dropdown).replace(
        queryParameters: {'type': type, 'limit': '50'},
      );
      final response = await http
          .get(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              if (token != null && token.isNotEmpty)
                'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return const [];
      }
      final decoded = jsonDecode(response.body);
      final list = decoded is Map<String, dynamic> && decoded['data'] is List
          ? (decoded['data'] as List).whereType<Map<String, dynamic>>().toList()
          : const <Map<String, dynamic>>[];
      if (list.isNotEmpty) {
        await NewBookingCache.instance.writeJson(cacheKey, list);
      }
      return list
          .map((e) => (e['label'] ?? e['name'] ?? '').toString().trim())
          .where((s) => s.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  final LeadItem lead;
  final TokenStorage _tokenStorage;

  LeadDetailTab _activeTab;
  String _status;
  bool _followUpEnabled;
  String _priority;
  String _assignedTo;
  DateTime? _followUpDateTime;
  bool _isSaving = false;
  bool _isDeleting = false;

  late List<DocumentTypeOption> _documentTypes;
  DocumentTypeOption? _selectedDocumentType;
  PickedDocumentFile? _selectedFile;
  bool _isUploadingDocument = false;
  String? _documentError;
  String? _documentTypesError;
  final List<LeadDocumentItem> _documents = [];

  final List<TaskItem> _leadTasks = [];
  bool _isLoadingTasks = false;
  bool _tasksLoaded = false;
  bool _documentTypesLoaded = false;
  bool _isLoadingDocumentTypes = false;
  String _taskSearchQuery = '';
  LeadTaskFollowUpFilter _taskFollowUpFilter = LeadTaskFollowUpFilter.all;

  final List<LeadTimelineEvent> _timelineEvents = [];
  final List<LeadChatMessage> _chatMessages = [];

  LeadDetailTab get activeTab => _activeTab;
  String get status => _status;
  bool get followUpEnabled => _followUpEnabled;
  String get priority => _priority;
  String get assignedTo => _assignedTo;
  DateTime? get followUpDateTime => _followUpDateTime;
  bool get isSaving => _isSaving;
  bool get isDeleting => _isDeleting;

  List<DocumentTypeOption> get documentTypes => _documentTypes;
  DocumentTypeOption? get selectedDocumentType => _selectedDocumentType;
  bool get isLoadingDocumentTypes => _isLoadingDocumentTypes;
  String? get documentTypesError => _documentTypesError;
  PickedDocumentFile? get selectedFile => _selectedFile;
  bool get isUploadingDocument => _isUploadingDocument;
  String? get documentError => _documentError;
  List<LeadDocumentItem> get documents => List.unmodifiable(_documents);
  bool get canUploadDocument =>
      !_isUploadingDocument &&
      _selectedFile != null &&
      _selectedDocumentType != null;

  List<TaskItem> get leadTasks => List.unmodifiable(_leadTasks);
  bool get isLoadingTasks => _isLoadingTasks;
  int get taskCount => _leadTasks.length;
  String get taskSearchQuery => _taskSearchQuery;
  LeadTaskFollowUpFilter get taskFollowUpFilter => _taskFollowUpFilter;
  int get followUpTaskCount => _leadTasks.where((t) => t.isFollowUp).length;
  int get notFollowUpTaskCount =>
      _leadTasks.where((t) => !t.isFollowUp).length;

  List<TaskItem> get filteredLeadTasks {
    final query = _taskSearchQuery.trim().toLowerCase();
    return _leadTasks
        .where((task) {
          final matchesFilter = switch (_taskFollowUpFilter) {
            LeadTaskFollowUpFilter.all => true,
            LeadTaskFollowUpFilter.followUp => task.isFollowUp,
            LeadTaskFollowUpFilter.notFollowUp => !task.isFollowUp,
          };
          final matchesQuery =
              query.isEmpty ||
              task.toUserName.toLowerCase().contains(query) ||
              task.statusName.toLowerCase().contains(query);
          return matchesFilter && matchesQuery;
        })
        .toList(growable: false);
  }

  void setTaskSearchQuery(String query) {
    if (_taskSearchQuery == query) return;
    _taskSearchQuery = query;
    notifyListeners();
  }

  void setTaskFollowUpFilter(LeadTaskFollowUpFilter filter) {
    if (_taskFollowUpFilter == filter) return;
    _taskFollowUpFilter = filter;
    notifyListeners();
    loadLeadTasks(force: true);
  }

  List<LeadTimelineEvent> get timelineEvents =>
      List.unmodifiable(_timelineEvents);
  List<LeadChatMessage> get chatMessages => List.unmodifiable(_chatMessages);

  String get displayName =>
      lead.leadName.trim().isNotEmpty ? lead.leadName.trim() : 'Unnamed Lead';

  String get avatarInitial {
    final name = displayName;
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  String get badgeLabel =>
      lead.statusName.trim().isNotEmpty ? lead.statusName.trim() : 'lead';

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

  void selectTab(LeadDetailTab tab) {
    if (_activeTab == tab) return;
    _activeTab = tab;
    notifyListeners();
    _loadTabData(tab);
  }

  /// Lazily triggers API calls only for the tab the user actually opens.
  void _loadTabData(LeadDetailTab tab) {
    switch (tab) {
      case LeadDetailTab.documents:
        if (!_documentTypesLoaded) {
          _loadDocumentTypes();
        }
      case LeadDetailTab.tasks:
        if (!_tasksLoaded) {
          loadLeadTasks();
        }
      case LeadDetailTab.profile:
      case LeadDetailTab.timeline:
      case LeadDetailTab.chat:
        break;
    }
  }

  void setStatus(String value) {
    if (_status == value) return;
    _status = value;
    _timelineEvents.insert(
      0,
      LeadTimelineEvent(
        title: 'Status changed to $value',
        subtitle: 'Updated on lead detail page',
        timestampLabel: _formatTimeNow(),
        icon: Icons.flag_outlined,
        color: AppColors.primary,
      ),
    );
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

  void setDocumentType(DocumentTypeOption value) {
    if (_selectedDocumentType == value) return;
    _selectedDocumentType = value;
    _documentError = null;
    notifyListeners();
  }

  Future<void> pickDocument() async {
    _documentError = null;
    notifyListeners();

    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: supportedExtensions,
        dialogTitle: 'Select document',
      );
      if (file == null) return;

      final ext = (file.extension ?? '').trim().toLowerCase();
      if (ext.isNotEmpty && !supportedExtensions.contains(ext)) {
        _documentError = '.$ext files are not supported.';
        notifyListeners();
        return;
      }

      final size = file.lengthSync() ?? await file.length() ?? 0;
      if (size > maxFileSizeBytes) {
        _documentError = 'File exceeds the 16 MB limit.';
        notifyListeners();
        return;
      }

      _selectedFile = PickedDocumentFile(
        name: file.name,
        extension: ext,
        sizeBytes: size,
        path: file.path,
      );
      notifyListeners();
    } catch (_) {
      _documentError = 'Unable to open file picker. Please try again.';
      notifyListeners();
    }
  }

  void clearSelectedFile() {
    _selectedFile = null;
    _documentError = null;
    notifyListeners();
  }

  /// Stores the selected document in the lead's document list and logs it on Timeline.
  Future<String?> uploadDocument({required String customName}) async {
    final file = _selectedFile;
    if (file == null) {
      _documentError = 'Please choose a file first.';
      notifyListeners();
      return _documentError;
    }

    _isUploadingDocument = true;
    _documentError = null;
    notifyListeners();

    try {
      await Future<void>.delayed(const Duration(milliseconds: 450));

      final trimmedName = customName.trim();
      final doc = LeadDocumentItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: trimmedName.isNotEmpty ? trimmedName : file.name,
        fileName: file.name,
        documentType: _selectedDocumentType?.name ?? 'Other',
        fileExtension: file.extension,
        sizeBytes: file.sizeBytes,
        uploadedAt: DateTime.now(),
        localPath: file.path,
      );

      _documents.insert(0, doc);
      _selectedFile = null;
      _timelineEvents.insert(
        0,
        LeadTimelineEvent(
          title: 'Document uploaded: ${doc.name}',
          subtitle: '${doc.documentType} • ${doc.formattedSize}',
          timestampLabel: _formatTimeNow(),
          icon: Icons.upload_file_outlined,
          color: const Color(0xFFC25219),
        ),
      );
      return null;
    } finally {
      _isUploadingDocument = false;
      notifyListeners();
    }
  }

  void removeDocument(String id) {
    _documents.removeWhere((doc) => doc.id == id);
    notifyListeners();
  }

  void sendChatMessage(String rawText) {
    final text = rawText.trim();
    if (text.isEmpty) return;

    final now = DateTime.now();
    _chatMessages.add(
      LeadChatMessage(
        id: now.microsecondsSinceEpoch.toString(),
        sender: 'You',
        text: text,
        timestamp: now,
        isMine: true,
      ),
    );
    _timelineEvents.insert(
      0,
      LeadTimelineEvent(
        title: 'Note added',
        subtitle: text,
        timestampLabel: _formatTimeNow(),
        icon: Icons.chat_bubble_outline_rounded,
        color: const Color(0xFF0D9488),
      ),
    );
    notifyListeners();
  }

  Future<DetailedPageModel> saveFollowUp({required String remark}) async {
    _isSaving = true;
    notifyListeners();
    try {
      final trimmedRemark = remark.trim();
      if (trimmedRemark.isNotEmpty) {
        _timelineEvents.insert(
          0,
          LeadTimelineEvent(
            title: 'Follow-up saved',
            subtitle: trimmedRemark,
            timestampLabel: _formatTimeNow(),
            icon: Icons.event_available_outlined,
            color: const Color(0xFFD97706),
          ),
        );
      }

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
        remark: trimmedRemark,
      );
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<String?> deleteLead() async {
    _isDeleting = true;
    notifyListeners();
    try {
      final token = await _tokenStorage.getToken();
      final response = await http
          .delete(
            Uri.parse('${Api.add_lead}/${lead.id}'),
            headers: {
              'Accept': 'application/json',
              if (token != null && token.isNotEmpty)
                'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return null;
      }

      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return decoded['message']?.toString() ??
              decoded['error']?.toString() ??
              'Failed to delete lead (${response.statusCode})';
        }
      } on FormatException {
        // Ignore HTML/non-JSON body.
      }
      return 'Failed to delete lead (${response.statusCode})';
    } catch (_) {
      return 'Unable to delete lead. Please try again.';
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }

  Future<void> loadLeadTasks({bool force = false}) async {
    if (_isLoadingTasks || lead.id <= 0) return;
    if (_tasksLoaded && !force) return;
    _isLoadingTasks = true;
    notifyListeners();

    try {
      final token = await _tokenStorage.getToken();
      final uri = Uri.parse(Api.leadTasks).replace(
        queryParameters: {
          'leadId': lead.id.toString(),
          'page': '1',
          'limit': '10',
          if (_taskFollowUpFilter == LeadTaskFollowUpFilter.followUp)
            'isFollow': '1',
          if (_taskFollowUpFilter == LeadTaskFollowUpFilter.notFollowUp)
            'isFollow': '0',
        },
      );
      final response = await http
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              if (token != null && token.isNotEmpty)
                'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode < 200 || response.statusCode >= 300) return;
      final decoded = jsonDecode(response.body);
      final rawList = decoded is Map<String, dynamic> && decoded['data'] is List
          ? (decoded['data'] as List).whereType<Map<String, dynamic>>()
          : decoded is List
          ? decoded.whereType<Map<String, dynamic>>()
          : const <Map<String, dynamic>>[];

      final items = rawList.map(TaskItem.fromJson).toList();

      _leadTasks
        ..clear()
        ..addAll(items);
      _tasksLoaded = true;
    } catch (_) {
      // Keep tasks empty silently if unavailable.
    } finally {
      _isLoadingTasks = false;
      notifyListeners();
    }
  }

  Future<void> retryLoadDocumentTypes() {
    _documentTypesLoaded = false;
    return _loadDocumentTypes();
  }

  Future<void> _loadDocumentTypes() async {
    if (_isLoadingDocumentTypes || _documentTypesLoaded) return;
    _isLoadingDocumentTypes = true;
    _documentTypesError = null;
    notifyListeners();
    try {
      final token = await _tokenStorage.getToken();
      final uri = Uri.parse(Api.dropdown).replace(
        queryParameters: {'type': 'document_type', 'limit': '50'},
      );
      final response = await http
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              if (token != null && token.isNotEmpty)
                'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        _documentTypesError =
            'Failed to load document types (${response.statusCode})';
        return;
      }
      _documentTypesLoaded = true;
      final decoded = jsonDecode(response.body);
      final list = decoded is Map<String, dynamic> && decoded['data'] is List
          ? (decoded['data'] as List).whereType<Map<String, dynamic>>()
          : const <Map<String, dynamic>>[];

      final options = list
          .map(DocumentTypeOption.fromJson)
          .where((item) => item.id > 0 && item.name.isNotEmpty)
          .toList();

      if (options.isEmpty) return;
      _documentTypes = options;
      if (!_documentTypes.any((t) => t.id == _selectedDocumentType?.id)) {
        _selectedDocumentType = _documentTypes.first;
      }
    } catch (_) {
      _documentTypesError = 'Unable to load document types.';
    } finally {
      _isLoadingDocumentTypes = false;
      notifyListeners();
    }
  }

  void _seedInitialTimeline() {
    if (lead.dateAdded.trim().isNotEmpty) {
      _timelineEvents.add(
        LeadTimelineEvent(
          title: 'Lead created',
          subtitle: displayName,
          timestampLabel: formatDateDmyFromString(lead.dateAdded),
          icon: Icons.person_add_alt_1_outlined,
          color: AppColors.primary,
        ),
      );
    }
    if (lead.assignedTo.trim().isNotEmpty) {
      _timelineEvents.add(
        LeadTimelineEvent(
          title: 'Assigned to ${lead.assignedTo}',
          subtitle: 'Owner updated',
          timestampLabel: lead.dateAdded.trim().isNotEmpty
              ? formatDateDmyFromString(lead.dateAdded)
              : 'Initial',
          icon: Icons.badge_outlined,
          color: const Color(0xFF4F46E5),
        ),
      );
    }
    if (lead.followUpDate.trim().isNotEmpty) {
      _timelineEvents.add(
        LeadTimelineEvent(
          title: 'Follow-up scheduled',
          subtitle: formatDateDmyFromString(lead.followUpDate),
          timestampLabel: 'Upcoming',
          icon: Icons.calendar_today_outlined,
          color: const Color(0xFFD97706),
        ),
      );
    }
  }

  String _formatTimeNow() {
    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}
