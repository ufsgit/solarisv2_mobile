/// Models for `GET /api/web/task-process-flow/next-task`.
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
      leadId: (data['leadId'] as num?)?.toInt(),
      loginUserId: (data['loginUserId'] as num?)?.toInt(),
      requiresEventSelection: data['requiresEventSelection'] == true,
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
      flowId: (json['flowId'] as num?)?.toInt() ?? 0,
      processFlowString: (json['processFlowString'] ?? '').toString(),
      enquiryForId: (json['enquiryForId'] as num?)?.toInt(),
      enquiryForName: json['enquiryForName']?.toString(),
      taskTypeId: (json['taskTypeId'] as num?)?.toInt(),
      taskTypeName: json['taskTypeName']?.toString(),
      statusId: (json['statusId'] as num?)?.toInt(),
      statusName: json['statusName']?.toString(),
      updateInLeadStatus: (json['updateInLeadStatus'] as num?)?.toInt() ?? 0,
      leadStatusId: (json['leadStatusId'] as num?)?.toInt(),
      leadStatusName: json['leadStatusName']?.toString(),
    );
  }
}

class ProcessFlowOption {
  const ProcessFlowOption({required this.optionId, required this.optionLabel});

  final int optionId;
  final String optionLabel;

  factory ProcessFlowOption.fromJson(Map<String, dynamic> json) {
    return ProcessFlowOption(
      optionId: ((json['optionId'] ?? json['id']) as num?)?.toInt() ?? 0,
      optionLabel: (json['optionLabel'] ?? json['label'] ?? '').toString(),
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
    required this.isViewOnly,
    required this.isEvent,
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
  final bool isViewOnly;
  final bool isEvent;
  final bool isDataEntry;
  final bool isMandatory;
  final String fieldName;
  final List<ProcessFlowOption> options;

  factory ProcessFlowCustomField.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    return ProcessFlowCustomField(
      id: (json['id'] as num?)?.toInt() ?? 0,
      flowId: (json['flowId'] as num?)?.toInt() ?? 0,
      customFieldId: (json['customFieldId'] as num?)?.toInt() ?? 0,
      customFieldName: (json['customFieldName'] ?? '').toString(),
      customFieldType: (json['customFieldType'] ?? 'text')
          .toString()
          .toLowerCase(),
      optionId: (json['optionId'] as num?)?.toInt(),
      optionName: json['optionName']?.toString(),
      isViewOnly: (json['isViewOnly'] as num?)?.toInt() == 1,
      isEvent: (json['isEvent'] as num?)?.toInt() == 1,
      isDataEntry: (json['isDataEntry'] as num?)?.toInt() == 1,
      isMandatory: (json['isMandatory'] as num?)?.toInt() == 1,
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

  factory ProcessFlowDocument.fromJson(Map<String, dynamic> json) {
    return ProcessFlowDocument(
      processFlowDocumentId:
          (json['processFlowDocumentId'] as num?)?.toInt() ?? 0,
      flowId: (json['flowId'] as num?)?.toInt() ?? 0,
      documentTypeId: (json['documentTypeId'] as num?)?.toInt() ?? 0,
      documentName: (json['documentName'] ?? '').toString(),
      isView: (json['isView'] as num?)?.toInt() == 1,
      isSelect: (json['isSelect'] as num?)?.toInt() == 1,
      isMandatory: (json['isMandatory'] as num?)?.toInt() == 1,
      documentPath: json['documentPath']?.toString(),
      uploadedFileName: json['uploadedFileName']?.toString(),
    );
  }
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

  factory ProcessFlowNextTask.fromJson(Map<String, dynamic> json) {
    return ProcessFlowNextTask(
      flowTaskId: (json['flowTaskId'] as num?)?.toInt() ?? 0,
      flowId: (json['flowId'] as num?)?.toInt() ?? 0,
      companyId: (json['companyId'] as num?)?.toInt(),
      companyName: json['companyName']?.toString(),
      branchId: (json['branchId'] as num?)?.toInt(),
      branchName: json['branchName']?.toString(),
      departmentId: (json['departmentId'] as num?)?.toInt(),
      departmentName: json['departmentName']?.toString(),
      taskTypeId: (json['taskTypeId'] as num?)?.toInt(),
      taskName: (json['taskName'] ?? '').toString(),
      showUser: (json['showUser'] as num?)?.toInt() == 1,
      userId: (json['userId'] as num?)?.toInt(),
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
