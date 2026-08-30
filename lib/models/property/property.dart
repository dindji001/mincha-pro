import '../level/levelModel.dart';
import '../propertyType/propertyTypeModel.dart';
import '../ville/villeModale.dart';

class Property {
  static bool _parseBool(dynamic value, {bool defaultValue = false}) {
    if (value == null) return defaultValue;
    if (value is bool) return value;
    if (value is num) return value != 0;
    final s = value.toString().trim().toLowerCase();
    if (s == '1' || s == 'true' || s == 'yes' || s == 'y') return true;
    if (s == '0' || s == 'false' || s == 'no' || s == 'n') return false;
    return defaultValue;
  }

  final int propertyId;
  final int ownerId;
  final int propertyTypeID;
  final int propertyLocation;
  final double propertyPrice;
  final double propertyArea;
  final bool piscine;
  final int? livingRoom;
  final int? bedroom;
  final int garagePlace;
  final int? bathroom;
  final int propertyLevel;
  final String? propertyAddress;
  final String? propertyDescription;
  final bool propertyApproved;
  final String? approvalComment;
  final String approvalDate;
  final int approverUser;
  final String? propertyDoc;
  final String createdAt;
  final String updatedAt;
  final PropertyType? propertyType;
  final Level? level;
  final Ville? ville;
  final List<String>? photos; // Assurez-vous que c'est une liste de chaînes
  Property({
    required this.propertyId,
    required this.ownerId,
    required this.propertyTypeID,
    required this.propertyLocation,
    required this.propertyPrice,
    required this.propertyArea,
    required this.piscine,
    this.livingRoom,
    this.bedroom,
    required this.garagePlace,
    this.bathroom,
    required this.propertyLevel,
    this.propertyAddress,
    this.propertyDescription,
    required this.propertyApproved,
    this.approvalComment,
    required this.approvalDate,
    required this.approverUser,
    this.propertyDoc,
    required this.createdAt,
    required this.updatedAt,
    this.propertyType,
    this.level,
    this.ville,
    this.photos, // Paramètre pour les photos
  });

  /// **Ajoute ces getters après le constructeur**
  DateTime get createdAtDate => DateTime.tryParse(createdAt) ?? DateTime.now();
  DateTime get updatedAtDate => DateTime.tryParse(updatedAt) ?? DateTime.now();
  DateTime get approvalDateTime =>
      DateTime.tryParse(approvalDate) ?? DateTime.now();

  // From JSON
  factory Property.fromJson(Map<String, dynamic> json) {
    // Vérifier si json est null ou vide
    print("Conversion JSON en Property: ${json['propertyId']}");

    try {
      return Property(
        propertyId: json['propertyId'] ?? 0,
        ownerId: json['ownerId'] ?? 0,
        propertyTypeID: json['propertyTypeID'] ?? 0,
        propertyLocation: json['propertyLocation'] ?? 0,
        propertyPrice:
            (json['propertyPrice'] != null)
                ? double.tryParse(json['propertyPrice'].toString()) ?? 0.0
                : 0.0,
        propertyArea:
            (json['propertyArea'] != null)
                ? double.tryParse(json['propertyArea'].toString()) ?? 0.0
                : 0.0,
        piscine: _parseBool(json['piscine']),
        livingRoom: json['livingRoom'],
        bedroom: json['bedroom'],
        garagePlace: json['garagePlace'] ?? 0,
        bathroom: json['bathroom'],
        propertyLevel: json['propertyLevel'] ?? 0,
        propertyAddress: json['propertyAddress'],
        propertyDescription: json['propertyDescription'],
        propertyApproved: _parseBool(json['propertyApproved']),
        approvalComment: json['approvalComment'],
        approvalDate: json['approvalDate'] ?? '',
        approverUser: json['approverUser'] ?? 0,
        propertyDoc: json['propertyDoc'],
        createdAt: json['createdAt'] ?? '',
        updatedAt: json['updatedAt'] ?? '',
        propertyType:
            json['propertytype'] != null
                ? PropertyType.fromJson(json['propertytype'])
                : null,
        level: json['level'] != null ? Level.fromJson(json['level']) : null,
        ville: json['ville'] != null ? Ville.fromJson(json['ville']) : null,
        photos:
            json['photos'] != null
                ? List<String>.from(
                  json['photos'].map((p) => p?.toString() ?? ''),
                )
                : [],
      );
    } catch (e) {
      print("Erreur lors de la conversion JSON en Property: $e");
      print("JSON problématique: $json");
      print(StackTrace.current);
      rethrow;
    }
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'propertyId': propertyId,
      'ownerId': ownerId,
      'propertyTypeID': propertyTypeID,
      'propertyLocation': propertyLocation,
      'propertyPrice': propertyPrice,
      'propertyArea': propertyArea,
      'piscine': piscine,
      'livingRoom': livingRoom,
      'bedroom': bedroom,
      'garagePlace': garagePlace,
      'bathroom': bathroom,
      'propertyLevel': propertyLevel,
      'propertyAddress': propertyAddress,
      'propertyDescription': propertyDescription,
      'propertyApproved': propertyApproved,
      'approvalComment': approvalComment,
      'approvalDate': approvalDate,
      'approverUser': approverUser,
      'propertyDoc': propertyDoc,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'propertytype': propertyType?.toJson(),
      'level': level?.toJson(),
      'ville': ville?.toJson(),
      'photos': photos, // Inclure les photos dans le JSON
    };
  }

  // CopyWith method
  Property copyWith({
    int? propertyId,
    int? ownerId,
    int? propertyTypeID,
    int? propertyLocation,
    double? propertyPrice,
    double? propertyArea,
    bool? piscine,
    int? livingRoom,
    int? bedroom,
    int? garagePlace,
    int? bathroom,
    int? propertyLevel,
    String? propertyAddress,
    String? propertyDescription,
    bool? propertyApproved,
    String? approvalComment,
    String? approvalDate,
    int? approverUser,
    String? propertyDoc,
    String? createdAt,
    String? updatedAt,
    PropertyType? propertyType,
    Level? level,
    Ville? ville,
    List<String>? photos,
  }) {
    return Property(
      propertyId: propertyId ?? this.propertyId,
      ownerId: ownerId ?? this.ownerId,
      propertyTypeID: propertyTypeID ?? this.propertyTypeID,
      propertyLocation: propertyLocation ?? this.propertyLocation,
      propertyPrice: propertyPrice ?? this.propertyPrice,
      propertyArea: propertyArea ?? this.propertyArea,
      piscine: piscine ?? this.piscine,
      livingRoom: livingRoom ?? this.livingRoom,
      bedroom: bedroom ?? this.bedroom,
      garagePlace: garagePlace ?? this.garagePlace,
      bathroom: bathroom ?? this.bathroom,
      propertyLevel: propertyLevel ?? this.propertyLevel,
      propertyAddress: propertyAddress ?? this.propertyAddress,
      propertyDescription: propertyDescription ?? this.propertyDescription,
      propertyApproved: propertyApproved ?? this.propertyApproved,
      approvalComment: approvalComment ?? this.approvalComment,
      approvalDate: approvalDate ?? this.approvalDate,
      approverUser: approverUser ?? this.approverUser,
      propertyDoc: propertyDoc ?? this.propertyDoc,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      propertyType: propertyType ?? this.propertyType,
      level: level ?? this.level,
      ville: ville ?? this.ville,
      photos: photos ?? this.photos, // Permet de modifier les photos
    );
  }
}
