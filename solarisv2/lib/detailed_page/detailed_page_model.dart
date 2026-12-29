import 'package:flutter/material.dart';

/// Tabs displayed inside [DetailedPage].
enum LeadDetailTab {
  profile('Profile'),
  timeline('Timeline'),
  documents('Documents'),
  tasks('Tasks'),
  chat('Chat');

  const LeadDetailTab(this.label);

  final String label;
}

/// Follow-up filter options shown inside the Lead Detail Tasks tab.
enum LeadTaskFollowUpFilter {
  all('All'),
  notFollowUp('Not Follow-up'),
  followUp('Follow-up');

  const LeadTaskFollowUpFilter(this.label);

  final String label;
}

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

/// Selectable document type returned by `/api/shared/dropdown?type=document_type`.
class DocumentTypeOption {
  const DocumentTypeOption({required this.id, required this.name});

  final int id;
  final String name;

  factory DocumentTypeOption.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['value'];
    final id = rawId is num ? rawId.toInt() : int.tryParse('$rawId') ?? 0;
    final name = (json['label'] ?? json['name'] ?? '').toString().trim();
    return DocumentTypeOption(id: id, name: name);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DocumentTypeOption && id == other.id && name == other.name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// Temporary metadata for a file chosen via the native file picker.
class PickedDocumentFile {
  const PickedDocumentFile({
    required this.name,
    required this.extension,
    required this.sizeBytes,
    this.path,
  });

  final String name;
  final String extension;
  final int sizeBytes;
  final String? path;

  String get formattedSize => LeadDocumentItem.formatBytes(sizeBytes);
}

/// Uploaded document entry attached to a lead.
class LeadDocumentItem {
  const LeadDocumentItem({
    required this.id,
    required this.name,
    required this.fileName,
    required this.documentType,
    required this.fileExtension,
    required this.sizeBytes,
    required this.uploadedAt,
    this.localPath,
  });

  final String id;
  final String name;
  final String fileName;
  final String documentType;
  final String fileExtension;
  final int sizeBytes;
  final DateTime uploadedAt;
  final String? localPath;

  String get formattedSize => formatBytes(sizeBytes);

  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  IconData get icon {
    switch (fileExtension.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf_outlined;
      case 'doc':
      case 'docx':
      case 'txt':
        return Icons.description_outlined;
      case 'xls':
      case 'xlsx':
      case 'csv':
        return Icons.table_chart_outlined;
      case 'png':
      case 'jpg':
      case 'jpeg':
      case 'webp':
      case 'gif':
        return Icons.image_outlined;
      case 'mp3':
      case 'wav':
      case 'm4a':
        return Icons.audiotrack_outlined;
      case 'mp4':
      case 'mov':
      case 'webm':
        return Icons.videocam_outlined;
      default:
        return Icons.insert_drive_file_outlined;
    }
  }

  Color get accentColor {
    switch (fileExtension.toLowerCase()) {
      case 'pdf':
        return const Color(0xFFDC2626);
      case 'xls':
      case 'xlsx':
      case 'csv':
        return const Color(0xFF15803D);
      case 'png':
      case 'jpg':
      case 'jpeg':
      case 'webp':
      case 'gif':
        return const Color(0xFF7C3AED);
      case 'mp3':
      case 'wav':
      case 'm4a':
        return const Color(0xFFD97706);
      case 'mp4':
      case 'mov':
      case 'webm':
        return const Color(0xFF2563EB);
      default:
        return const Color(0xFFC25219);
    }
  }
}

/// Chronological entry rendered in the Timeline tab.
class LeadTimelineEvent {
  const LeadTimelineEvent({
    required this.title,
    required this.subtitle,
    required this.timestampLabel,
    required this.icon,
    required this.color,
  });

  final String title;
  final String subtitle;
  final String timestampLabel;
  final IconData icon;
  final Color color;
}

/// Internal chat/note message displayed in the Chat tab.
class LeadChatMessage {
  const LeadChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    required this.isMine,
  });

  final String id;
  final String sender;
  final String text;
  final DateTime timestamp;
  final bool isMine;
}
