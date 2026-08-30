class DocTypeResponse {
  final List<DocType> docType;

  DocTypeResponse({required this.docType});

  factory DocTypeResponse.fromJson(Map<String, dynamic> json) {
    return DocTypeResponse(
      docType: (json['docType'] as List)
          .map((item) => DocType.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'docType': docType.map((item) => item.toJson()).toList(),
    };
  }
}

class DocType {
  final int accountDocTypeId;
  final String accountDocTypeName;

  DocType({
    required this.accountDocTypeId,
    required this.accountDocTypeName,
  });

  factory DocType.fromJson(Map<String, dynamic> json) {
    return DocType(
      accountDocTypeId: json['accountDocTypeId'] ?? 0,
      accountDocTypeName: json['accountDocTypeName'] ?? 'Inconnu',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accountDocTypeId': accountDocTypeId,
      'accountDocTypeName': accountDocTypeName,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DocType && 
           other.accountDocTypeId == accountDocTypeId &&
           other.accountDocTypeName == accountDocTypeName;
  }

  @override
  int get hashCode => accountDocTypeId.hashCode ^ accountDocTypeName.hashCode;
}
