import 'package:flutter/material.dart';
import 'package:minchapro/utils/appTheme.dart';
import '../../../models/paiement/paiementModel.dart';

class PaiementWidget extends StatelessWidget {
  final PaiementModel paiement;

  const PaiementWidget({super.key, required this.paiement});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 30,
          width: 30,
          decoration: BoxDecoration(
            color: AppTheme.color.whithColor.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(40),
            image: DecorationImage(
              image: AssetImage(AppTheme.asset.utilisateur),
              fit: BoxFit.fitWidth,
            ),
          ),
        ),
      ],
    );
  }
}
