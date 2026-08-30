class PropertyType {
  final int propertyTypeId;
  final String propertyTypeName;

  PropertyType({
    required this.propertyTypeId,
    required this.propertyTypeName,
  });

  // Méthode pour créer une instance à partir d'un JSON
  factory PropertyType.fromJson(Map<String, dynamic> json) {
    return PropertyType(
      propertyTypeId: json['propertyTypeId'],
      propertyTypeName: json['propertyTypeName'],
    );
  }

  // Méthode pour convertir une instance en JSON
  Map<String, dynamic> toJson() {
    return {
      'propertyTypeId': propertyTypeId,
      'propertyTypeName': propertyTypeName,
    };
  }
}

class PropertyResponse {
  final List<PropertyType> propertyType;
  final int statutcode;

  PropertyResponse({
    required this.propertyType,
    required this.statutcode,
  });

  // Méthode pour créer une instance à partir d'un JSON
  factory PropertyResponse.fromJson(Map<String, dynamic> json) {
    return PropertyResponse(
      propertyType: (json['propertyType'] as List)
          .map((item) => PropertyType.fromJson(item))
          .toList(),
      statutcode: json['statutcode'],
    );
  }

  // Méthode pour convertir une instance en JSON
  Map<String, dynamic> toJson() {
    return {
      'propertyType': propertyType.map((type) => type.toJson()).toList(),
      'statutcode': statutcode,
    };
  }
}
