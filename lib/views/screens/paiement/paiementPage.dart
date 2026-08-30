import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../utils/appTheme.dart';
import '../../../viewModels/paiement/paiementViewModel.dart';
import '../../widgets/paiement/paiementWidget.dart';
import '../../widgets/paiement/progressionBarWidget.dart';
import '../../widgets/paiement/soldeContainerWidget.dart';

class PaiementPage extends StatelessWidget {
  const PaiementPage({super.key});

  @override
  Widget build(BuildContext context) {
    final PaiementViewModel paiementViewModel = Get.find<PaiementViewModel>();

    final TextEditingController clientController = TextEditingController();
    final TextEditingController bienController = TextEditingController();
    final TextEditingController montantMinController = TextEditingController();
    final TextEditingController montantMaxController = TextEditingController();
    DateTimeRange? selectedDateRange;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Paiements',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: AppTheme.color.primaryColor,
        centerTitle: true,
      ),
      body: Column(
        children: [

           _buildPaiementSection(),
          // Système de filtres
          Column(
             crossAxisAlignment: CrossAxisAlignment.start,
            children: [
             Text(
                    "Historique des Paiements",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ExpansionTile(
                  title: const Text(
                    "Filtres avancés",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  leading: Icon(Icons.filter_list, color: AppTheme.color.primaryColor),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        children: [
                          TextField(
                            controller: clientController,
                            decoration: InputDecoration(
                              labelText: "Nom du client",
                              prefixIcon: const Icon(Icons.person),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: bienController,
                            decoration: InputDecoration(
                              labelText: "Nom du bien",
                              prefixIcon: const Icon(Icons.home),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: montantMinController,
                                  decoration: InputDecoration(
                                    labelText: "Montant min",
                                    prefixIcon: const Icon(Icons.attach_money),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: montantMaxController,
                                  decoration: InputDecoration(
                                    labelText: "Montant max",
                                    prefixIcon: const Icon(Icons.attach_money),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: () async {
                              final picked = await showDateRangePicker(
                                context: context,
                                firstDate: DateTime(2000),
                                lastDate: DateTime.now(),
                                initialDateRange: selectedDateRange,
                              );
                              if (picked != null) {
                                selectedDateRange = picked;
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.color.primaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text("Sélectionner une plage de dates"),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    paiementViewModel.applyFilter(
                                      nomClient: clientController.text.isNotEmpty
                                          ? clientController.text
                                          : null,
                                      idBien: bienController.text.isNotEmpty
                                          ? bienController.text
                                          : null,
                                      montantPayeMin: montantMinController.text.isNotEmpty
                                          ? double.tryParse(montantMinController.text)
                                          : null,
                                      montantPayeMax: montantMaxController.text.isNotEmpty
                                          ? double.tryParse(montantMaxController.text)
                                          : null,
                                      dateRange: selectedDateRange,
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.color.primaryColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: const Text("Appliquer les filtres"),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: () {
                                  clientController.clear();
                                  bienController.clear();
                                  montantMinController.clear();
                                  montantMaxController.clear();
                                  selectedDateRange = null;
                                  paiementViewModel.resetFilters();
                                },
                                icon: const Icon(Icons.clear),
                                color: Colors.red,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Liste des paiements modernisée
          Expanded(
            child: Obx(() {
              final paiements = paiementViewModel.filteredPaiements;

              if (paiements.isEmpty) {
                return const Center(
                  child: Text(
                    "Aucune transaction correspondante.",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(8.0),
                itemCount: paiements.length,
                itemBuilder: (context, index) {
                  final paiement = paiements[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8.0),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.color.primaryColor,
                        child: const Icon(
                          Icons.attach_money,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        paiement.nomClient,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            "Bien : ${paiement.idBien}",
                            style: const TextStyle(fontSize: 14, color: Colors.black87),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Date : ${DateFormat('dd MMM yyyy', 'fr_FR').format(paiement.datePaiement)}",
                            style: const TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Montant payé : ${paiement.montantPaye.toStringAsFixed(2)} FCFA",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.color.primaryColor,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      trailing: Text(
                        "${paiement.montantTotal.toStringAsFixed(2)} FCFA",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
  Widget _buildPaiementSection() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Column(
            children: [
              Stack(
                children: [
                  SoldecContainerWidget(),
                  Positioned(
                    right: 0,
                    child: Obx(() {
                      final paiements = Get.find<PaiementViewModel>().paiements;
                      if (paiements.isEmpty) {
                        return Center(child: Text("Aucun paiement effectué"));
                      }
                      final derniersPaiements =
                          paiements.take(3).toList(); // Les 5 derniers
                      return Container(
                        decoration: BoxDecoration(
                            color: AppTheme.color.secondaryColor,
                            borderRadius: BorderRadius.circular(10)),
                        child: Column(
                          children: derniersPaiements.map((paiement) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                  right: 15, left: 15, top: 10, bottom: 10),
                              child: PaiementWidget(paiement: paiement),
                            );
                          }).toList(),
                        ),
                      );
                    }),
                  ),
                ],
              ),
              SizedBox(
                height: 15,
              ),
              ProgressionBarWidget()
            ],
          ),
        ],
      ),
    );
  }
}
