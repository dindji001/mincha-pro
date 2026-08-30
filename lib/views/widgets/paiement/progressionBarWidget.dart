import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:minchapro/viewModels/paiement/paiementViewModel.dart';

import '../../../utils/appTheme.dart';

class ProgressionBarWidget extends StatelessWidget {
  const ProgressionBarWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Calcul du pourcentage de progression
    final PaiementViewModel paiementViewModel = Get.find<PaiementViewModel>();

    final double progression = paiementViewModel.montantPayeGlobal > 0
        ? (paiementViewModel.montantPayeGlobal /
            paiementViewModel.montantTotalGlobal)
        : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Progression des paiements",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 10),
        Stack(
          children: [
            // Fond de la barre
            Container(
              height: 20,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            // Barre de progression
            Container(
              height: 20,
              width: MediaQuery.of(context).size.width * progression,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.color.primaryColor,
                    AppTheme.color.secondaryColor
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "${(progression * 100).toStringAsFixed(1)}%",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            Text(
              "${paiementViewModel.montantPayeGlobal.toStringAsFixed(2)} / ${paiementViewModel.montantTotalGlobal.toStringAsFixed(2)} FCFA",
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
