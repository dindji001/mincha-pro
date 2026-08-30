// Modèle de visite
class Visite {
  final String id;
  final String bienTitre;
  final DateTime dateVisite;
  final String visiteur;

  Visite({
    required this.id,
    required this.bienTitre,
    required this.dateVisite,
    required this.visiteur,
  });

  // Convertir une visite à partir d'un JSON
  factory Visite.fromJson(Map<String, dynamic> json) {
    return Visite(
      id: json['id'] ?? '',
      bienTitre: json['bienTitre'] ?? '',
      dateVisite: DateTime.parse(json['dateVisite'] ?? DateTime.now().toString()),
      visiteur: json['visiteur'] ?? '',
    );
  }

  // Convertir une visite en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bienTitre': bienTitre,
      'dateVisite': dateVisite.toIso8601String(),
      'visiteur': visiteur,
    };
  }
}