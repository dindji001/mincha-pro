class PropertyPhoto {
  final int propertyPhotoId;
  final String propertyPhotoName;
  final int propertyId;

  PropertyPhoto({
    required this.propertyPhotoId,
    required this.propertyPhotoName,
    required this.propertyId,
  });

  /// Factory pour convertir un JSON en instance de `PropertyPhoto`
  factory PropertyPhoto.fromJson(Map<String, dynamic> json) {
    return PropertyPhoto(
      propertyPhotoId: json['propertyPhotoId'],
      propertyPhotoName: json['propertyPhotoName'],
      propertyId: json['propertyID'],
    );
  }

  /// Méthode pour convertir une instance en JSON
  Map<String, dynamic> toJson() {
    return {
      'propertyPhotoId': propertyPhotoId,
      'propertyPhotoName': propertyPhotoName,
      'propertyID': propertyId,
    };
  }
}
