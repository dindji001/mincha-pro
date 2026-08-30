class AnnouncementResponse {
  final List<AnnouncementType> announcementType;
  final int statutCode;

  AnnouncementResponse({
    required this.announcementType,
    required this.statutCode,
  });

  factory AnnouncementResponse.fromJson(Map<String, dynamic> json) {
    return AnnouncementResponse(
      announcementType:
          (json['announcementType'] as List)
              .map((e) => AnnouncementType.fromJson(e))
              .toList(),
      statutCode: json['statutcode'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'announcementType': announcementType.map((e) => e.toJson()).toList(),
      'statutcode': statutCode,
    };
  }
}

class AnnouncementType {
  final int announcementTypeId;
  final String announcementTypeName;
  final String createdAt;
  final String updatedAt;

  AnnouncementType({
    required this.announcementTypeId,
    required this.announcementTypeName,
    this.createdAt = '',
    this.updatedAt = '',
  });

  DateTime get createdAtDate => DateTime.tryParse(createdAt) ?? DateTime.now();
  DateTime get updatedAtDate => DateTime.tryParse(updatedAt) ?? DateTime.now();

  factory AnnouncementType.fromJson(Map<String, dynamic> json) {
    return AnnouncementType(
      announcementTypeId: json['announcementTypeId'] ?? 0,
      announcementTypeName: json['announcementTypeName'] ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'announcementTypeId': announcementTypeId,
      'announcementTypeName': announcementTypeName,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
