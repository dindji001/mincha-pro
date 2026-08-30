import 'package:get/get.dart';

class AnnouncementResponse {
  List<Announcement> announcement;
  int statutCode;

  AnnouncementResponse({required this.announcement, required this.statutCode});

  factory AnnouncementResponse.fromJson(Map<String, dynamic> json) {
    var announcementsJson = json['announcement'] as List;
    List<Announcement> announcementsList =
        announcementsJson
            .map((announcement) => Announcement.fromJson(announcement))
            .toList();

    return AnnouncementResponse(
      announcement: announcementsList,
      statutCode: json['statutcode'],
    );
  }
}

class Announcement {
  static int _parseInt(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? defaultValue;
  }

  static double _parseDouble(dynamic value, {double defaultValue = 0.0}) {
    if (value == null) return defaultValue;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? defaultValue;
  }

  static bool _parseBool(dynamic value, {bool defaultValue = false}) {
    if (value == null) return defaultValue;
    if (value is bool) return value;
    if (value is num) return value != 0;
    final s = value.toString().trim().toLowerCase();
    if (s == '1' || s == 'true' || s == 'yes' || s == 'y') return true;
    if (s == '0' || s == 'false' || s == 'no' || s == 'n') return false;
    return defaultValue;
  }

  int announcementId;
  int announcementProperty;
  String announcementCode;
  int announcementTypeID;
  double propertyPrice;
  String propertyDescription;
  int announcementStatusID;
  int announcementView;
  DateTime createdAt;
  DateTime updatedAt;
  Property property;
  AnnouncementType announcementType;
  RxBool IsFavorite; // Utilise RxBool pour la réactivité
  int visitCount;

  Announcement({
    required this.announcementId,
    required this.announcementProperty,
    required this.announcementCode,
    required this.announcementTypeID,
    required this.propertyPrice,
    required this.propertyDescription,
    required this.announcementStatusID,
    required this.announcementView,
    required this.createdAt,
    required this.updatedAt,
    required this.property,
    required this.announcementType,
    required this.IsFavorite,
    required this.visitCount,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    try {
      final now = DateTime.now();
      final createdAt =
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? now;
      final updatedAt =
          DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? createdAt;

      return Announcement(
        announcementId: _parseInt(json['announcementId']),
        announcementProperty: _parseInt(json['announcementProperty']),
        announcementCode: json['announcementCode']?.toString() ?? '',
        announcementTypeID: _parseInt(json['announcementTypeID']),
        propertyPrice: _parseDouble(json['propertyPrice']),
        propertyDescription: json['propertyDescription']?.toString() ?? '',
        announcementStatusID: _parseInt(json['announcementStatusID']),
        announcementView: _parseInt(json['announcementView']),
        visitCount: _parseInt(json['visitCount']),
        createdAt: createdAt,
        updatedAt: updatedAt,
        property:
            (json['property'] is Map<String, dynamic>)
                ? Property.fromJson(json['property'] as Map<String, dynamic>)
                : Property.fromJson(const <String, dynamic>{}),
        announcementType:
            (json['announcementType'] is Map<String, dynamic>)
                ? AnnouncementType.fromJson(
                  json['announcementType'] as Map<String, dynamic>,
                )
                : (json['announcementtype'] is Map<String, dynamic>)
                ? AnnouncementType.fromJson(
                  json['announcementtype'] as Map<String, dynamic>,
                )
                : AnnouncementType(
                  announcementTypeId: _parseInt(json['announcementTypeID']),
                  announcementTypeName: '',
                  createdAt: createdAt,
                  updatedAt: updatedAt,
                ),
        IsFavorite: RxBool(
          _parseBool(
            json['IsFavorite'] ?? json['isFavorite'],
            defaultValue: false,
          ),
        ),
      );
    } catch (e, stackTrace) {
      print("Erreur fatale lors du parsing d'une annonce: $e");
      print(stackTrace);
      rethrow;
    }
  }
}

class Property {
  static int _parseInt(dynamic value, {int defaultValue = 0}) {
    return Announcement._parseInt(value, defaultValue: defaultValue);
  }

  static double _parseDouble(dynamic value, {double defaultValue = 0.0}) {
    return Announcement._parseDouble(value, defaultValue: defaultValue);
  }

  static bool _parseBool(dynamic value, {bool defaultValue = false}) {
    return Announcement._parseBool(value, defaultValue: defaultValue);
  }

  int propertyId;
  int ownerId;
  int propertyTypeID;
  int propertyLocation;
  double propertyPrice;
  double propertyArea;
  bool piscine;
  int livingRoom;
  int bedroom;
  int garagePlace;
  int bathroom;
  int propertyLevel;
  bool propertyApproved;
  String? approvalComment;
  DateTime? approvalDate;
  String? approverUser;
  int? propertyDocTypeID;
  String? propertyDoc;
  DateTime createdAt;
  DateTime updatedAt;
  PropertyType propertyType;
  Level level;
  Ville ville;
  List<PropertyPhoto> propertyPhotos;

  Property({
    required this.propertyId,
    required this.ownerId,
    required this.propertyTypeID,
    required this.propertyLocation,
    required this.propertyPrice,
    required this.propertyArea,
    required this.piscine,
    required this.livingRoom,
    required this.bedroom,
    required this.garagePlace,
    required this.bathroom,
    required this.propertyLevel,
    required this.propertyApproved,
    this.approvalComment,
    this.approvalDate,
    this.approverUser,
    this.propertyDocTypeID,
    this.propertyDoc,
    required this.createdAt,
    required this.updatedAt,
    required this.propertyType,
    required this.level,
    required this.ville,
    required this.propertyPhotos,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    try {
      var photosJson = (json['propertyPhotos'] ?? json['propertyphotos'] ?? []) as List;
      List<PropertyPhoto> photosList = [];
      for (var photo in photosJson) {
        if (photo is Map<String, dynamic>) {
          photosList.add(PropertyPhoto.fromJson(photo));
        }
      }

      return Property(
        propertyId: _parseInt(json['propertyId']),
        ownerId: _parseInt(json['ownerId']),
        propertyTypeID: _parseInt(
          json['propertyTypeID'] ?? json['propertytype']?['propertyTypeId'],
        ),
        propertyLocation: _parseInt(
          json['propertyLocation'] ?? json['ville']?['villeID'],
        ),
        propertyPrice: _parseDouble(json['propertyPrice']),
        propertyArea: _parseDouble(json['propertyArea']),
        piscine: _parseBool(json['piscine']),
        livingRoom: _parseInt(json['livingRoom']),
        bedroom: _parseInt(json['bedroom']),
        garagePlace: _parseInt(json['garagePlace']),
        bathroom: _parseInt(json['bathroom']),
        propertyLevel: _parseInt(json['propertyLevel']),
        propertyApproved: _parseBool(json['propertyApproved']),
        approvalComment: json['approvalComment']?.toString(),
        approvalDate:
            json['approvalDate'] != null
                ? DateTime.tryParse(json['approvalDate'].toString())
                : null,
        approverUser: json['approverUser']?.toString(),
        propertyDocTypeID:
            json['propertyDocTypeID'] != null
                ? _parseInt(json['propertyDocTypeID'])
                : null,
        propertyDoc: json['propertyDoc']?.toString(),
        createdAt:
            DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
            DateTime.now(),
        updatedAt:
            DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
            DateTime.now(),
        propertyType:
            (json['propertyType'] is Map<String, dynamic>)
                ? PropertyType.fromJson(json['propertyType'] as Map<String, dynamic>)
                : (json['propertytype'] is Map<String, dynamic>
                    ? PropertyType.fromJson(json['propertytype'] as Map<String, dynamic>)
                    : PropertyType(propertyTypeId: 0, propertyTypeName: '')),
        level:
            (json['level'] is Map<String, dynamic>)
                ? Level.fromJson(json['level'] as Map<String, dynamic>)
                : Level(levelId: 0, levelName: ''),
        ville:
            (json['ville'] is Map<String, dynamic>)
                ? Ville.fromJson(json['ville'] as Map<String, dynamic>)
                : Ville(
                  villeId: 0,
                  villeName: '',
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                ),
        propertyPhotos: photosList,
      );
    } catch (e, stackTrace) {
      print("Erreur lors du parsing d'une propriété: $e");
      print(stackTrace);
      rethrow;
    }
  }
}

class AnnouncementType {
  int announcementTypeId;
  String announcementTypeName;
  DateTime createdAt;
  DateTime updatedAt;

  AnnouncementType({
    required this.announcementTypeId,
    required this.announcementTypeName,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AnnouncementType.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    final createdAt =
        DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? now;
    final updatedAt =
        DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? createdAt;

    return AnnouncementType(
      announcementTypeId: Announcement._parseInt(json['announcementTypeId']),
      announcementTypeName: json['announcementTypeName']?.toString() ?? '',
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

class PropertyType {
  int propertyTypeId;
  String propertyTypeName;

  PropertyType({required this.propertyTypeId, required this.propertyTypeName});

  factory PropertyType.fromJson(Map<String, dynamic> json) {
    return PropertyType(
      propertyTypeId: Announcement._parseInt(json['propertyTypeId']),
      propertyTypeName: json['propertyTypeName']?.toString() ?? '',
    );
  }
}

class Level {
  int levelId;
  String levelName;

  Level({required this.levelId, required this.levelName});

  factory Level.fromJson(Map<String, dynamic> json) {
    return Level(
      levelId: Announcement._parseInt(json['levelId']),
      levelName: json['levelName']?.toString() ?? '',
    );
  }
}

class Ville {
  int villeId;
  String villeName;
  DateTime createdAt;
  DateTime updatedAt;

  Ville({
    required this.villeId,
    required this.villeName,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Ville.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    final createdAt =
        DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? now;
    final updatedAt =
        DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? createdAt;

    return Ville(
      villeId: Announcement._parseInt(json['villeId'] ?? json['villeID']),
      villeName: json['villeName']?.toString() ?? '',
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

class PropertyPhoto {
  int propertyPhotoId;
  String propertyPhotoName;
  int propertyID;

  PropertyPhoto({
    required this.propertyPhotoId,
    required this.propertyPhotoName,
    required this.propertyID,
  });

  factory PropertyPhoto.fromJson(Map<String, dynamic> json) {
    return PropertyPhoto(
      propertyPhotoId: Announcement._parseInt(json['propertyPhotoId']),
      propertyPhotoName: json['propertyPhotoName']?.toString() ?? '',
      propertyID: Announcement._parseInt(json['propertyID']),
    );
  }
}
