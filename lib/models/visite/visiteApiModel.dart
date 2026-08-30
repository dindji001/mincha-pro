class VisiteApi {
  final int visitId;
  final String visitDate;
  final String visitTime;
  final String visitStatus;
  final String visitorName;
  final String visitorPhone;
  final String visitorEmail;
  final int announcementId;
  final String propertyTitle;
  final String propertyAddress;
  final String propertyCity;
  final DateTime createdAt;
  final bool isVisited;
  final bool isContactUnlocked;

  VisiteApi({
    required this.visitId,
    required this.visitDate,
    required this.visitTime,
    required this.visitStatus,
    required this.visitorName,
    required this.visitorPhone,
    required this.visitorEmail,
    required this.announcementId,
    required this.propertyTitle,
    required this.propertyAddress,
    required this.propertyCity,
    required this.createdAt,
    required this.isVisited,
    this.isContactUnlocked = false,
  });

  static int _parseInt(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  factory VisiteApi.fromJson(Map<String, dynamic> json) {
    return VisiteApi(
      visitId: _parseInt(json['visitId'] ?? json['VisitId']),
      visitDate: json['visitDate'] ?? json['visitScheduledDate'] ?? '',
      visitTime: json['visitTime'] ?? json['visitScheduledHour'] ?? '',
      visitStatus:
          json['visitStatus'] ??
          (json['visiteStatus'] == 1
              ? 'Confirmée'
              : json['visiteStatus'] == 2
              ? 'Refusée'
              : json['visiteStatus'] == 3
              ? 'Annulée'
              : 'En attente'),
      visitorName: json['visitorName'] ?? '',
      visitorPhone: json['visitorPhone'] ?? json['contactClient'] ?? '',
      visitorEmail: json['visitorEmail'] ?? '',
      announcementId: _parseInt(
        json['announcementId'] ??
            json['propertyAnnouncement'] ??
            (json['announcement'] != null
                ? json['announcement']['announcementId']
                : 0),
      ),
      propertyTitle:
          json['propertyTitle'] ??
          (json['announcement'] != null
              ? json['announcement']['announcementCode']
              : ''),
      propertyAddress: json['propertyAddress'] ?? '',
      propertyCity: json['propertyCity'] ?? '',
      createdAt:
          json['createdAt'] != null
              ? DateTime.parse(json['createdAt'])
              : DateTime.now(),
      isVisited: json['isVisited'] == true,
      isContactUnlocked: json['isContactUnlocked'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'visitId': visitId,
      'visitDate': visitDate,
      'visitTime': visitTime,
      'visitStatus': visitStatus,
      'visitorName': visitorName,
      'visitorPhone': visitorPhone,
      'visitorEmail': visitorEmail,
      'announcementId': announcementId,
      'propertyTitle': propertyTitle,
      'propertyAddress': propertyAddress,
      'propertyCity': propertyCity,
      'createdAt': createdAt.toIso8601String(),
      'isVisited': isVisited,
      'isContactUnlocked': isContactUnlocked,
    };
  }

  VisiteApi copyWith({
    int? visitId,
    String? visitDate,
    String? visitTime,
    String? visitStatus,
    String? visitorName,
    String? visitorPhone,
    String? visitorEmail,
    int? announcementId,
    String? propertyTitle,
    String? propertyAddress,
    String? propertyCity,
    DateTime? createdAt,
    bool? isVisited,
    bool? isContactUnlocked,
  }) {
    return VisiteApi(
      visitId: visitId ?? this.visitId,
      visitDate: visitDate ?? this.visitDate,
      visitTime: visitTime ?? this.visitTime,
      visitStatus: visitStatus ?? this.visitStatus,
      visitorName: visitorName ?? this.visitorName,
      visitorPhone: visitorPhone ?? this.visitorPhone,
      visitorEmail: visitorEmail ?? this.visitorEmail,
      announcementId: announcementId ?? this.announcementId,
      propertyTitle: propertyTitle ?? this.propertyTitle,
      propertyAddress: propertyAddress ?? this.propertyAddress,
      propertyCity: propertyCity ?? this.propertyCity,
      createdAt: createdAt ?? this.createdAt,
      isVisited: isVisited ?? this.isVisited,
      isContactUnlocked: isContactUnlocked ?? this.isContactUnlocked,
    );
  }
}

class VisiteResponse {
  final List<VisiteApi> visits;
  final String message;

  VisiteResponse({required this.visits, required this.message});

  factory VisiteResponse.fromJson(Map<String, dynamic> json) {
    List<VisiteApi> visitsList = [];

    if (json['visits'] != null) {
      visitsList =
          (json['visits'] as List)
              .map((visit) => VisiteApi.fromJson(visit))
              .toList();
    }

    return VisiteResponse(visits: visitsList, message: json['message'] ?? '');
  }
}
