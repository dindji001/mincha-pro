import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:minchapro/utils/navigation_service.dart';
import '../../../models/visite/ visiteModel.dart';
import '../../../viewModels/balance/balanceViewModel.dart';

import '../../../views/screens/visites/detailVisitePage.dart';

class VisiteCard extends StatelessWidget {
  final Visite visite;

  const VisiteCard({super.key, required this.visite});

  @override
  Widget build(BuildContext context) {
    final balanceViewModel =
        Get.find<
          BalanceViewModel
        >(); // Récupérer l'instance de BalanceViewModel

    // Vérifier si le solde est inférieur à 600
    bool isBalanceLow = balanceViewModel.balance.value < 200;

    return GestureDetector(
      onTap: () {
        if (isBalanceLow) {
          // Si le solde est insuffisant, demander de recharger le compte
          _showRechargeDialog(context);
        } else {
          // Si le solde est suffisant, naviguer vers la page de la visite (ou une autre action)
          routeAnimation(context, VisiteDetailsPage(visite: visite));
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Stack(
          children: [
            // Liste des visites (floue et avec cadenas si le solde est faible)
            Opacity(
              opacity:
                  isBalanceLow
                      ? 0.5
                      : 1.0, // Appliquer une opacité si le solde est faible
              child: Row(
                children: [
                  // Photo de l'utilisateur
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage(
                      'assets/images/user_placeholder.png',
                    ), // Remplacez par l'image réelle si disponible
                  ),
                  SizedBox(width: 16),
                  // Informations sur la visite
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          visite.bienTitre,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 14,
                              color: Colors.grey,
                            ),
                            SizedBox(width: 4),
                            Text(
                              "${visite.dateVisite.day}/${visite.dateVisite.month}/${visite.dateVisite.year} à ${visite.dateVisite.hour}:${visite.dateVisite.minute.toString().padLeft(2, '0')}",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.person, size: 14, color: Colors.grey),
                            SizedBox(width: 4),
                            Text(
                              visite.visiteur,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Ajout du cadenas et effet de flou
            if (isBalanceLow) ...[
              Positioned(
                top: 8,
                right: 8,
                child: Icon(
                  Icons.lock,
                  size: 40,
                  color: Colors.grey.withOpacity(0.7),
                ),
              ),
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                  child: Container(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Fonction pour afficher le dialog de recharge
  void _showRechargeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Solde Insuffisant'),
          content: Text(
            'Votre solde est insuffisant. Veuillez recharger votre compte pour continuer.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                // Fermer le dialog
                Navigator.of(context).pop();
              },
              child: Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                // Logic pour rediriger vers la page de recharge
                Navigator.of(context).pop();
                // Naviguer vers la page de recharge ou autre
                // Navigator.push(context, MaterialPageRoute(builder: (context) => RechargePage()));
              },
              child: Text('Recharger'),
            ),
          ],
        );
      },
    );
  }
}
