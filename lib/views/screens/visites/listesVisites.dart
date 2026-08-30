import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../viewModels/visite/visiteApiViewModel.dart';
import '../../widgets/visite/visiteApiCardWidget.dart';

class AllVisites extends StatelessWidget {
  final String accountToken;

  const AllVisites({super.key, required this.accountToken});

  @override
  Widget build(BuildContext context) {
    // Utiliser VisiteApiViewModel au lieu de VisiteViewModel
    final visiteApiViewModel = Get.find<VisiteApiViewModel>();

    // Charger les visites API
    visiteApiViewModel.fetchOwnerVisits(accountToken);

    return Scaffold(
      appBar: AppBar(title: Text('Toutes les demandes de visite')),
      body: RefreshIndicator(
        onRefresh: () => visiteApiViewModel.fetchOwnerVisits(accountToken),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              // Affichage des visites dans un Obx pour la gestion de l'état réactif
              Expanded(
                child: Obx(() {
                  if (visiteApiViewModel.isLoading.value) {
                    return Center(child: CircularProgressIndicator());
                  }

                  if (visiteApiViewModel.errorMessage.value.isNotEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Erreur: ${visiteApiViewModel.errorMessage.value}",
                            style: TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 20),
                          ElevatedButton(
                            onPressed:
                                () => visiteApiViewModel.fetchOwnerVisits(
                                  accountToken,
                                ),
                            child: Text("Réessayer"),
                          ),
                        ],
                      ),
                    );
                  }

                  final visits = visiteApiViewModel.visits;

                  if (visits.isEmpty) {
                    return Center(child: Text("Aucune visite programmée"));
                  }

                  return ListView.builder(
                    itemCount: visits.length,
                    itemBuilder: (context, index) {
                      return VisiteApiCard(
                        visite: visits[index],
                        accountToken: accountToken,
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
