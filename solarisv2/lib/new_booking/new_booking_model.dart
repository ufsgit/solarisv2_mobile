enum LeadPriority { low, medium, high }

extension LeadPriorityX on LeadPriority {
  String get apiName => switch (this) {
    LeadPriority.low => 'Low',
    LeadPriority.medium => 'Medium',
    LeadPriority.high => 'High',
  };
}

class DropdownOption {
  const DropdownOption({required this.id, required this.name, this.extra});

  final String id;
  final String name;
  final String? extra;

  factory DropdownOption.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['value'] ?? json['_id'] ?? '';
    final rawName =
        json['name'] ??
        json['label'] ??
        json['title'] ??
        json['statusName'] ??
        json['code'] ??
        '';
    final rawExtra =
        json['statusTypeName'] ?? json['typeName'] ?? json['statusType'];
    return DropdownOption(
      id: rawId.toString().trim(),
      name: rawName.toString().trim(),
      extra: rawExtra?.toString().trim(),
    );
  }

  Map<String, dynamic> toIdNameJson() => {
    'id': int.tryParse(id) ?? id,
    'name': name,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DropdownOption &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name;

  @override
  int get hashCode => Object.hash(id, name);
}

class CustomFieldOption {
  const CustomFieldOption({
    required this.optionId,
    required this.optionLabel,
    this.sortOrder = 0,
  });

  final String optionId;
  final String optionLabel;
  final int sortOrder;

  factory CustomFieldOption.fromJson(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      return CustomFieldOption(
        optionId: (raw['optionId'] ?? raw['id'] ?? '').toString(),
        optionLabel:
            (raw['optionLabel'] ?? raw['label'] ?? raw['name'] ?? '')
                .toString()
                .trim(),
        sortOrder: (raw['sortOrder'] as num?)?.toInt() ?? 0,
      );
    }
    return CustomFieldOption(optionId: '', optionLabel: raw.toString().trim());
  }
}

class CustomFieldDefinition {
  const CustomFieldDefinition({
    required this.fieldId,
    required this.fieldName,
    required this.fieldLabel,
    required this.fieldType,
    this.sortOrder = 0,
    this.isRequired = false,
    this.isDuplicateCheck = false,
    this.options = const [],
  });

  final String fieldId;
  final String fieldName;
  final String fieldLabel;
  final String fieldType;
  final int sortOrder;
  final bool isRequired;
  final bool isDuplicateCheck;
  final List<CustomFieldOption> options;

  static const Set<String> systemFieldNames = {
    'lead_name',
    'country_code',
    'phone',
    'email',
    'source_name',
    'priority_name',
    'address',
  };

  bool get isSystemField => systemFieldNames.contains(fieldName);

  factory CustomFieldDefinition.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    final parsedOptions = <CustomFieldOption>[];
    if (rawOptions is List) {
      for (final item in rawOptions) {
        final opt = CustomFieldOption.fromJson(item);
        if (opt.optionLabel.isNotEmpty) parsedOptions.add(opt);
      }
      parsedOptions.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }

    return CustomFieldDefinition(
      fieldId: (json['fieldId'] ?? json['id'] ?? '').toString(),
      fieldName: (json['fieldName'] ?? json['name'] ?? json['key'] ?? '')
          .toString()
          .trim(),
      fieldLabel:
          (json['fieldLabel'] ??
                  json['label'] ??
                  json['name'] ??
                  'Custom Field')
              .toString()
              .trim(),
      fieldType: (json['fieldType'] ?? json['type'] ?? 'text')
          .toString()
          .toLowerCase()
          .trim(),
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      isRequired: json['isRequired'] == true || json['is_required'] == 1,
      isDuplicateCheck:
          json['isDuplicateCheck'] == true || json['is_duplicate_check'] == 1,
      options: parsedOptions,
    );
  }
}

class CustomFieldSection {
  const CustomFieldSection({
    required this.sectionId,
    required this.sectionName,
    this.sectionSortOrder = 0,
    this.fields = const [],
  });

  final String sectionId;
  final String sectionName;
  final int sectionSortOrder;
  final List<CustomFieldDefinition> fields;

  factory CustomFieldSection.fromJson(Map<String, dynamic> json) {
    final rawFields = json['fields'];
    final parsedFields = <CustomFieldDefinition>[];
    if (rawFields is List) {
      for (final item in rawFields) {
        if (item is Map<String, dynamic>) {
          final field = CustomFieldDefinition.fromJson(item);
          if (field.fieldName.isNotEmpty) parsedFields.add(field);
        }
      }
      parsedFields.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }

    return CustomFieldSection(
      sectionId: (json['sectionId'] ?? json['id'] ?? '').toString(),
      sectionName: (json['sectionName'] ?? json['name'] ?? 'Details')
          .toString()
          .trim(),
      sectionSortOrder: (json['sectionSortOrder'] as num?)?.toInt() ?? 0,
      fields: parsedFields,
    );
  }
}

class StatusRule {
  const StatusRule({
    this.isTransfer = 0,
    this.isFollow = false,
    this.isRemark = false,
    this.transferId,
    this.transferName,
    this.statusTypeName,
  });

  final int isTransfer;
  final bool isFollow;
  final bool isRemark;
  final String? transferId;
  final String? transferName;
  final String? statusTypeName;

  bool get showCompany => isTransfer == 3 || isTransfer == 4;
  bool get lockCompany => isTransfer == 3 && transferId != null;

  bool get showBranch => isTransfer == 2 || isTransfer == 3 || isTransfer == 4;
  bool get lockBranch => isTransfer == 2 && transferId != null;

  bool get showDepartment => isTransfer >= 1;
  bool get lockDepartment => isTransfer == 1 && transferId != null;

  bool get showEmployee => isTransfer >= 1;

  bool get isLossStatus =>
      statusTypeName != null && RegExp(r'loss', caseSensitive: false).hasMatch(statusTypeName!);

  factory StatusRule.fromJson(Map<String, dynamic> json) {
    final rawTransfer = json['isTransfer'];
    int parsedTransfer = 0;
    if (rawTransfer is num) {
      parsedTransfer = rawTransfer.toInt();
    } else if (rawTransfer == true) {
      parsedTransfer = 1;
    } else if (rawTransfer is String) {
      parsedTransfer = int.tryParse(rawTransfer) ?? 0;
    }

    final rawTransferId = json['transferId']?.toString().trim();
    final rawTransferName = json['transferName']?.toString().trim();
    final rawStatusType =
        (json['statusTypeName'] ?? json['statusType'] ?? json['typeName'])
            ?.toString()
            .trim();

    return StatusRule(
      isTransfer: parsedTransfer,
      isFollow: json['isFollow'] == true || json['isFollow'] == 1,
      isRemark: json['isRemark'] == true || json['isRemark'] == 1,
      transferId: (rawTransferId != null && rawTransferId.isNotEmpty)
          ? rawTransferId
          : null,
      transferName: (rawTransferName != null && rawTransferName.isNotEmpty)
          ? rawTransferName
          : null,
      statusTypeName: (rawStatusType != null && rawStatusType.isNotEmpty)
          ? rawStatusType
          : null,
    );
  }
}

class NewBookingModel {
  const NewBookingModel({
    required this.name,
    this.countryCode = '+91',
    required this.phone,
    this.email = '',
    this.address = '',
    required this.status,
    this.statusType = 'Open',
    this.sourceId,
    this.sourceName,
    this.priorityId,
    required this.priorityName,
    required this.followUpEnabled,
    this.followUpDate,
    this.company,
    this.companyId,
    this.branch,
    this.branchId,
    this.department,
    this.departmentId,
    this.enquiryForItems = const [],
    this.assignedTo,
    this.assignedToId,
    this.remarks,
    this.lossReason,
    this.customFields = const {},
  });

  final String name;
  final String countryCode;
  final String phone;
  final String email;
  final String address;
  final String status;
  final String statusType;
  final String? sourceId;
  final String? sourceName;
  final String? priorityId;
  final String priorityName;
  final bool followUpEnabled;
  final DateTime? followUpDate;
  final String? company;
  final String? companyId;
  final String? branch;
  final String? branchId;
  final String? department;
  final String? departmentId;
  final List<DropdownOption> enquiryForItems;
  final String? assignedTo;
  final String? assignedToId;
  final String? remarks;
  final String? lossReason;
  final Map<String, dynamic> customFields;

  String? get formattedFollowUpDate {
    if (!followUpEnabled || followUpDate == null) return null;
    final dt = followUpDate!;
    final yyyy = dt.year.toString().padLeft(4, '0');
    final mm = dt.month.toString().padLeft(2, '0');
    final dd = dt.day.toString().padLeft(2, '0');
    return '$yyyy-$mm-$dd';
  }

  Map<String, dynamic> toAddLeadJson() {
    final followUp = formattedFollowUpDate;
    final efNames = enquiryForItems.map((e) => e.name).join(', ');
    final primaryEfId = enquiryForItems.isNotEmpty
        ? int.tryParse(enquiryForItems.first.id) ?? enquiryForItems.first.id
        : null;

    return <String, dynamic>{
      'leadName': name,
      'countryCode': countryCode,
      'phone': phone,
      if (email.isNotEmpty) 'email': email,
      if (address.isNotEmpty) 'address': address,
      if (sourceId != null && sourceId!.isNotEmpty)
        'sourceId': int.tryParse(sourceId!) ?? sourceId,
      if (sourceName != null && sourceName!.isNotEmpty)
        'sourceName': sourceName,
      if (priorityId != null && priorityId!.isNotEmpty)
        'priorityId': int.tryParse(priorityId!) ?? priorityId,
      if (priorityName.isNotEmpty) 'priorityName': priorityName,
      'enquiryForId': ?primaryEfId,
      if (efNames.isNotEmpty) 'enquiryForName': efNames,
      if (enquiryForItems.isNotEmpty)
        'enquiryForItems': enquiryForItems.map((e) => e.toIdNameJson()).toList(),
      'statusName': status,
      'statusTypeName': statusType,
      if (companyId != null && companyId!.isNotEmpty)
        'companyId': int.tryParse(companyId!) ?? companyId,
      if (company != null && company!.isNotEmpty) 'companyName': company,
      if (branchId != null && branchId!.isNotEmpty)
        'branchId': int.tryParse(branchId!) ?? branchId,
      if (branch != null && branch!.isNotEmpty) 'branchName': branch,
      if (departmentId != null && departmentId!.isNotEmpty)
        'departmentId': int.tryParse(departmentId!) ?? departmentId,
      if (department != null && department!.isNotEmpty)
        'departmentName': department,
      if (assignedToId != null && assignedToId!.isNotEmpty)
        'assignedToId': int.tryParse(assignedToId!) ?? assignedToId,
      if (assignedTo != null && assignedTo!.isNotEmpty)
        'assignedToName': assignedTo,
      'isFollow': followUpEnabled,
      'followUpDate': ?followUp,
      if (remarks != null && remarks!.isNotEmpty) 'remarks': remarks,
      if (lossReason != null && lossReason!.isNotEmpty)
        'lossReason': lossReason,
      if (customFields.isNotEmpty) 'customFields': customFields,
    };
  }
}
