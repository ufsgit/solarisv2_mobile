/// Models for `GET /api/shared/task-process-flow/next-task`.
class TaskProcessFlowResponse {
  const TaskProcessFlowResponse({
    this.leadId,
    this.loginUserId,
    required this.requiresEventSelection,
    this.flow,
    this.customFields = const [],
    this.documents = const [],
    this.nextTasks = const [],
  });

  final int? leadId;
  final int? loginUserId;
  final bool requiresEventSelection;
  final TaskProcessFlow? flow;
  final List<ProcessFlowCustomField> customFields;
  final List<ProcessFlowDocument> documents;
  final List<ProcessFlowNextTask> nextTasks;

  factory TaskProcessFlowResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final rawFlow = data['flow'];
    final rawFields = data['customFields'];
    final rawDocs = data['documents'];
    final rawNext = data['nextTasks'];

    return TaskProcessFlowResponse(
      leadId: _parseNullableInt(data['leadId']),
      loginUserId: _parseNullableInt(data['loginUserId']),
      requiresEventSelection: _parseBool(data['requiresEventSelection']),
      flow: rawFlow is Map<String, dynamic>
          ? TaskProcessFlow.fromJson(rawFlow)
          : null,
      customFields: rawFields is List
          ? rawFields
                .whereType<Map<String, dynamic>>()
                .map(ProcessFlowCustomField.fromJson)
                .toList()
          : const [],
      documents: rawDocs is List
          ? rawDocs
                .whereType<Map<String, dynamic>>()
                .map(ProcessFlowDocument.fromJson)
                .toList()
          : const [],
      nextTasks: rawNext is List
          ? rawNext
                .whereType<Map<String, dynamic>>()
                .map(ProcessFlowNextTask.fromJson)
                .toList()
          : const [],
    );
  }
}

class TaskProcessFlow {
  const TaskProcessFlow({
    required this.flowId,
    required this.processFlowString,
    this.enquiryForId,
    this.enquiryForName,
    this.taskTypeId,
    this.taskTypeName,
    this.statusId,
    this.statusName,
    required this.updateInLeadStatus,
    this.leadStatusId,
    this.leadStatusName,
  });

  final int flowId;
  final String processFlowString;
  final int? enquiryForId;
  final String? enquiryForName;
  final int? taskTypeId;
  final String? taskTypeName;
  final int? statusId;
  final String? statusName;
  final int updateInLeadStatus;
  final int? leadStatusId;
  final String? leadStatusName;

  factory TaskProcessFlow.fromJson(Map<String, dynamic> json) {
    return TaskProcessFlow(
      flowId: _parseInt(json['flowId']),
      processFlowString: (json['processFlowString'] ?? '').toString(),
      enquiryForId: _parseNullableInt(json['enquiryForId']),
      enquiryForName: json['enquiryForName']?.toString(),
      taskTypeId: _parseNullableInt(json['taskTypeId']),
      taskTypeName: json['taskTypeName']?.toString(),
      statusId: _parseNullableInt(json['statusId']),
      statusName: json['statusName']?.toString(),
      updateInLeadStatus: _parseInt(json['updateInLeadStatus']),
      leadStatusId: _parseNullableInt(json['leadStatusId']),
      leadStatusName: json['leadStatusName']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'flowId': flowId,
    'processFlowString': processFlowString,
    'updateInLeadStatus': updateInLeadStatus,
    'leadStatusId': leadStatusId,
    'leadStatusName': leadStatusName,
  };
}

class ProcessFlowOption {
  const ProcessFlowOption({required this.optionId, required this.optionLabel});

  final int optionId;
  final String optionLabel;

  factory ProcessFlowOption.fromJson(Map<String, dynamic> json) {
    return ProcessFlowOption(
      optionId: _parseInt(json['optionId'] ?? json['id']),
      optionLabel: (json['optionLabel'] ?? json['label'] ?? json['name'] ?? '')
          .toString(),
    );
  }
}

class ProcessFlowCustomField {
  const ProcessFlowCustomField({
    required this.id,
    required this.flowId,
    required this.customFieldId,
    required this.customFieldName,
    required this.customFieldType,
    this.optionId,
    this.optionName,
    this.currentOptionId,
    this.currentValue,
    required this.isViewOnly,
    required this.isEvent,
    this.isFlow = false,
    required this.isDataEntry,
    required this.isMandatory,
    required this.fieldName,
    this.options = const [],
  });

  final int id;
  final int flowId;
  final int customFieldId;
  final String customFieldName;
  final String customFieldType;
  final int? optionId;
  final String? optionName;
  final int? currentOptionId;
  final String? currentValue;
  final bool isViewOnly;
  final bool isEvent;
  final bool isFlow;
  final bool isDataEntry;
  final bool isMandatory;
  final String fieldName;
  final List<ProcessFlowOption> options;

  /// Non-empty token used for hidden `isEvent` auto-trigger checks.
  String? get autoEventToken {
    if (currentOptionId != null && currentOptionId! > 0) {
      return '$currentOptionId';
    }
    final raw = currentValue?.trim();
    if (raw != null && raw.isNotEmpty) return raw;
    return null;
  }

  /// Display text for read-only (`isViewOnly == 1 && isDataEntry == 0`) fields.
  String get readOnlyDisplayValue {
    final current = currentValue?.trim();
    if (current != null && current.isNotEmpty) return current;
    final opt = optionName?.trim();
    if (opt != null && opt.isNotEmpty) return opt;
    return '—';
  }

  factory ProcessFlowCustomField.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    return ProcessFlowCustomField(
      id: _parseInt(json['id']),
      flowId: _parseInt(json['flowId']),
      customFieldId: _parseInt(json['customFieldId']),
      customFieldName: (json['customFieldName'] ?? json['name'] ?? '')
          .toString(),
      customFieldType: (json['customFieldType'] ?? 'text')
          .toString()
          .toLowerCase(),
      optionId: _parseNullableInt(json['optionId']),
      optionName: json['optionName']?.toString(),
      currentOptionId: _parseNullableInt(json['currentOptionId']),
      currentValue: json['currentValue']?.toString(),
      isViewOnly: _parseBool(json['isViewOnly']),
      isEvent: _parseBool(json['isEvent']),
      isFlow: _parseBool(json['isFlow']),
      isDataEntry: _parseBool(json['isDataEntry']),
      isMandatory: _parseBool(json['isMandatory']),
      fieldName: (json['fieldName'] ?? '').toString(),
      options: rawOptions is List
          ? rawOptions
                .whereType<Map<String, dynamic>>()
                .map(ProcessFlowOption.fromJson)
                .toList()
          : const [],
    );
  }
}

class ProcessFlowDocument {
  const ProcessFlowDocument({
    required this.processFlowDocumentId,
    required this.flowId,
    required this.documentTypeId,
    required this.documentName,
    required this.isView,
    required this.isSelect,
    required this.isMandatory,
    this.documentPath,
    this.uploadedFileName,
  });

  final int processFlowDocumentId;
  final int flowId;
  final int documentTypeId;
  final String documentName;
  final bool isView;
  final bool isSelect;
  final bool isMandatory;
  final String? documentPath;
  final String? uploadedFileName;

  bool get hasFile => documentPath != null && documentPath!.trim().isNotEmpty;

  ProcessFlowDocument copyWith({
    String? documentPath,
    String? uploadedFileName,
  }) {
    return ProcessFlowDocument(
      processFlowDocumentId: processFlowDocumentId,
      flowId: flowId,
      documentTypeId: documentTypeId,
      documentName: documentName,
      isView: isView,
      isSelect: isSelect,
      isMandatory: isMandatory,
      documentPath: documentPath ?? this.documentPath,
      uploadedFileName: uploadedFileName ?? this.uploadedFileName,
    );
  }

  factory ProcessFlowDocument.fromJson(Map<String, dynamic> json) {
    return ProcessFlowDocument(
      processFlowDocumentId: _parseInt(json['processFlowDocumentId']),
      flowId: _parseInt(json['flowId']),
      documentTypeId: _parseInt(json['documentTypeId']),
      documentName: (json['documentName'] ?? '').toString(),
      isView: _parseBool(json['isView']),
      isSelect: _parseBool(json['isSelect']),
      isMandatory: _parseBool(json['isMandatory']),
      documentPath: json['documentPath']?.toString(),
      uploadedFileName: json['uploadedFileName']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'processFlowDocumentId': processFlowDocumentId,
    'documentTypeId': documentTypeId,
    'documentName': documentName,
    'isView': isView ? 1 : 0,
    'isSelect': isSelect ? 1 : 0,
    'isMandatory': isMandatory ? 1 : 0,
    'documentPath': documentPath,
    'uploadedFileName': uploadedFileName,
  };
}

class ProcessFlowNextTask {
  const ProcessFlowNextTask({
    required this.flowTaskId,
    required this.flowId,
    this.companyId,
    this.companyName,
    this.branchId,
    this.branchName,
    this.departmentId,
    this.departmentName,
    this.taskTypeId,
    required this.taskName,
    required this.showUser,
    this.userId,
    this.userName,
  });

  final int flowTaskId;
  final int flowId;
  final int? companyId;
  final String? companyName;
  final int? branchId;
  final String? branchName;
  final int? departmentId;
  final String? departmentName;
  final int? taskTypeId;
  final String taskName;
  final bool showUser;
  final int? userId;
  final String? userName;

  bool get needsUserSelection => showUser && (userId == null || userId! <= 0);

  ProcessFlowNextTask copyWith({int? userId, String? userName}) {
    return ProcessFlowNextTask(
      flowTaskId: flowTaskId,
      flowId: flowId,
      companyId: companyId,
      companyName: companyName,
      branchId: branchId,
      branchName: branchName,
      departmentId: departmentId,
      departmentName: departmentName,
      taskTypeId: taskTypeId,
      taskName: taskName,
      showUser: showUser,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
    );
  }

  factory ProcessFlowNextTask.fromJson(Map<String, dynamic> json) {
    return ProcessFlowNextTask(
      flowTaskId: _parseInt(json['flowTaskId']),
      flowId: _parseInt(json['flowId']),
      companyId: _parseNullableInt(json['companyId']),
      companyName: json['companyName']?.toString(),
      branchId: _parseNullableInt(json['branchId']),
      branchName: json['branchName']?.toString(),
      departmentId: _parseNullableInt(json['departmentId']),
      departmentName: json['departmentName']?.toString(),
      taskTypeId: _parseNullableInt(json['taskTypeId']),
      taskName: (json['taskName'] ?? '').toString(),
      showUser: _parseBool(json['showUser']),
      userId: _parseNullableInt(json['userId']),
      userName: json['userName']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'flowTaskId': flowTaskId,
    'flowId': flowId,
    'companyId': companyId,
    'companyName': companyName,
    'branchId': branchId,
    'branchName': branchName,
    'departmentId': departmentId,
    'departmentName': departmentName,
    'taskTypeId': taskTypeId,
    'taskName': taskName,
    'showUser': showUser ? 1 : 0,
    'userId': userId,
    'userName': userName,
  };
}

int _parseInt(dynamic value, [int fallback = 0]) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? fallback;
  return fallback;
}

int? _parseNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

bool _parseBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  final text = value?.toString().trim().toLowerCase() ?? '';
  return text == 'true' || text == '1';
}
