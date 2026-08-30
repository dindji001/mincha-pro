class PaiementModel {
  final String id;
  final String nomClient;
  final String idBien; // Identifiant du bien immobilier
  final double montantTotal; // Montant total à payer
  final double montantPaye; // Montant déjà payé
  final double restantPayer; // Calculé automatiquement à partir de montantTotal et montantPaye
  final DateTime datePaiement;

  PaiementModel({
    required this.id,
    required this.nomClient,
    required this.idBien,
    required this.montantTotal,
    required this.montantPaye,
    required this.datePaiement,
  }) : restantPayer = montantTotal - montantPaye;

  // Méthode pour mettre à jour le montant payé et recalculer le reste à payer
  PaiementModel copyWith({
    String? id,
    String? nomClient,
    String? idBien,
    double? montantTotal,
    double? montantPaye,
    DateTime? datePaiement,
  }) {
    return PaiementModel(
      id: id ?? this.id,
      nomClient: nomClient ?? this.nomClient,
      idBien: idBien ?? this.idBien,
      montantTotal: montantTotal ?? this.montantTotal,
      montantPaye: montantPaye ?? this.montantPaye,
      datePaiement: datePaiement ?? this.datePaiement,
    );
  }
}
