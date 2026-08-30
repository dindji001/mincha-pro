class Ville {
  final int villeId;
  final String villeName;

  Ville({required this.villeId, required this.villeName});

  // From JSON
  factory Ville.fromJson(Map<String, dynamic> json) {
    final dynamic rawId =
        json['villeId'] ?? json['villeID'] ?? json['ville_id'];
    final int parsedId =
        rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '') ?? 0;

    return Ville(
      villeId: parsedId,
      villeName: (json['villeName'] ?? json['name'] ?? '').toString(),
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {'villeId': villeId, 'villeName': villeName};
  }

  // Static method to handle list of Villes
  static List<Ville> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => Ville.fromJson(json)).toList();
  }
}
