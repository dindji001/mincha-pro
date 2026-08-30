class Bien {
  final String id;
  final String titre;
  final String adresse;
  final String statut; // Exemples : "Disponible", "Loué", "En attente"
  final String type; // Exemples : "Appartement", "Maison", "Terrain"
  final String imageUrl; // URL de l'image associée au bien
  final DateTime dateAjout; // Date d'ajout ou de dernière modification
  final bool papiersComplet; // Prix du bien en euros

  Bien({
    required this.id,
    required this.titre,
    required this.adresse,
    required this.statut,
    required this.type,
    required this.imageUrl,
    required this.dateAjout,
    required this.papiersComplet,
  });

  // Méthode pour convertir un JSON en Bien
  factory Bien.fromJson(Map<String, dynamic> json) {
    return Bien(
      id: json['id'] ?? '',
      titre: json['titre'] ?? '',
      adresse: json['adresse'] ?? '',
      statut: json['statut'] ?? 'Disponible',
      type: json['type'] ?? 'Inconnu',
      imageUrl: json['imageUrl'] ?? '',
      dateAjout: DateTime.parse(json['dateAjout'] ?? DateTime.now().toString()),
      papiersComplet: json['papiersComplet'] ?? false,
    );
  }

  // Méthode pour convertir un Bien en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titre': titre,
      'adresse': adresse,
      'statut': statut,
      'type': type,
      'imageUrl': imageUrl,
      'dateAjout': dateAjout.toIso8601String(),
      'papiersComplet': papiersComplet,
    };
  }
}
