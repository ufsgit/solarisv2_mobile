class CompanyCodeModel {
  const CompanyCodeModel({
    required this.companyCode,
    this.companyName,
  });

  final String companyCode;
  final String? companyName;

  factory CompanyCodeModel.fromJson(Map<String, dynamic> json) {
    return CompanyCodeModel(
      companyCode: (json['companyCode'] ?? json['code'] ?? '').toString(),
      companyName: json['companyName']?.toString() ?? json['name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'companyCode': companyCode,
        if (companyName != null) 'companyName': companyName,
      };
}
