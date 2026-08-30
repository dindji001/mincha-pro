import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../models/paiement/paiementModel.dart';

class PaiementViewModel extends GetxController {
  var paiements = <PaiementModel>[].obs;
   var filteredPaiements = <PaiementModel>[].obs; // Liste filtrée

  @override
  void onInit() {
    super.onInit();
    loadPaiements(); // Charger les paiements au démarrage
    filteredPaiements.value = paiements; // Initialisation sans filtre
  }
  // Reset filters to show all payments
  void resetFilters() {
    filteredPaiements.value = paiements;
  }

 void loadPaiements() {
  // Exemple de données fictives (remplacer par un appel API ou une base de données)
  paiements.value = [
    PaiementModel(
      id: "1",
      nomClient: "Jean Dupont",
      idBien: "BIEN001",
      montantTotal: 1000.0,
      montantPaye: 200.0,
      datePaiement: DateTime.now(),
    ),
    PaiementModel(
      id: "2",
      nomClient: "Marie Curie",
      idBien: "BIEN002",
      montantTotal: 2000.0,
      montantPaye: 500.0,
      datePaiement: DateTime.now().subtract(Duration(days: 1)),
    ),
    PaiementModel(
      id: "3",
      nomClient: "Paul Valéry",
      idBien: "BIEN003",
      montantTotal: 1500.0,
      montantPaye: 300.0,
      datePaiement: DateTime.now().subtract(Duration(days: 2)),
    ),
    PaiementModel(
      id: "4",
      nomClient: "Alice Martin",
      idBien: "BIEN004",
      montantTotal: 1200.0,
      montantPaye: 400.0,
      datePaiement: DateTime.now().subtract(Duration(days: 3)),
    ),
    PaiementModel(
      id: "5",
      nomClient: "Luc Dupuis",
      idBien: "BIEN005",
      montantTotal: 2500.0,
      montantPaye: 1000.0,
      datePaiement: DateTime.now().subtract(Duration(days: 4)),
    ),
    PaiementModel(
      id: "6",
      nomClient: "Elodie Garnier",
      idBien: "BIEN006",
      montantTotal: 1800.0,
      montantPaye: 800.0,
      datePaiement: DateTime.now().subtract(Duration(days: 5)),
    ),
    PaiementModel(
      id: "7",
      nomClient: "Marc Lemoine",
      idBien: "BIEN007",
      montantTotal: 2200.0,
      montantPaye: 1000.0,
      datePaiement: DateTime.now().subtract(Duration(days: 6)),
    ),
    PaiementModel(
      id: "8",
      nomClient: "Clara Morel",
      idBien: "BIEN008",
      montantTotal: 3000.0,
      montantPaye: 1500.0,
      datePaiement: DateTime.now().subtract(Duration(days: 7)),
    ),
    PaiementModel(
      id: "9",
      nomClient: "Julien Fabre",
      idBien: "BIEN009",
      montantTotal: 1400.0,
      montantPaye: 600.0,
      datePaiement: DateTime.now().subtract(Duration(days: 8)),
    ),
    PaiementModel(
      id: "10",
      nomClient: "Sophie Bernard",
      idBien: "BIEN010",
      montantTotal: 2600.0,
      montantPaye: 1100.0,
      datePaiement: DateTime.now().subtract(Duration(days: 9)),
    ),
  ];
}
// Total des montants à payer
  double get montantTotalGlobal {
    return paiements.fold(0.0, (sum, paiement) => sum + paiement.montantTotal);
  }

  // Total des montants payés
  double get montantPayeGlobal {
    return paiements.fold(0.0, (sum, paiement) => sum + paiement.montantPaye);
  }
 // Paiements du mois en cours
  List<PaiementModel> get paiementsDuMois {
    final currentMonth = DateTime.now().month;
    final currentYear = DateTime.now().year;
    return paiements.where((paiement) {
      return paiement.datePaiement.month == currentMonth &&
          paiement.datePaiement.year == currentYear;
    }).toList();
  }

  // Total des paiements du mois en cours
  double get totalPaiementsDuMois {
    return paiementsDuMois.fold(0.0, (sum, paiement) => sum + paiement.montantPaye);
  }

  // Nom du mois en cours
  String get moisEnCours {
    return DateFormat.MMMM('fr_FR').format(DateTime.now());
  }

  void applyFilter({
    String? nomClient,
    String? idBien,
    DateTimeRange? dateRange,
    double? montantPayeMin,
    double? montantPayeMax,
  }) {
    filteredPaiements.value = paiements.where((paiement) {
      final matchesNomClient = nomClient == null ||
          paiement.nomClient.toLowerCase().contains(nomClient.toLowerCase());
      final matchesIdBien = idBien == null ||
          paiement.idBien.toLowerCase().contains(idBien.toLowerCase());
      final matchesDate = dateRange == null ||
          (paiement.datePaiement.isAfter(dateRange.start) &&
              paiement.datePaiement.isBefore(dateRange.end));
      final matchesMontantPayeMin = montantPayeMin == null ||
          paiement.montantPaye >= montantPayeMin;
      final matchesMontantPayeMax = montantPayeMax == null ||
          paiement.montantPaye <= montantPayeMax;

      return matchesNomClient &&
          matchesIdBien &&
          matchesDate &&
          matchesMontantPayeMin &&
          matchesMontantPayeMax;
    }).toList();
  }

}
