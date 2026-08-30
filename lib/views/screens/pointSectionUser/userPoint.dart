import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../utils/appTheme.dart';
import '../../../viewModels/balance/balanceViewModel.dart';
import '../../widgets/paiement/progressionBarWidget.dart';

class UserPointSection extends StatefulWidget {
  final BalanceViewModel balanceViewModel;

  const UserPointSection({super.key, required this.balanceViewModel});

  @override
  State<UserPointSection> createState() => UserPointSectionState();
}

class UserPointSectionState extends State<UserPointSection> {
  bool isBalanceVisible = true; // Variable pour gérer la visibilité des points

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final balance = widget.balanceViewModel.balance.value;
      final formatted = NumberFormat.decimalPattern().format(balance);

      return Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.color.primaryColor,
              AppTheme.color.secondaryColor,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre et bouton "Gérer"
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.account_balance_wallet, color: Colors.white),
                    const SizedBox(width: 8),
                    const Text(
                      "Mes points",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    // Action pour gérer le solde
                  },
                  child: Text(
                    "Gérer",
                    style: TextStyle(
                      color: Colors.yellowAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Section Balance avec animation et visibilité
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child:
                      isBalanceVisible
                          ? Text(
                            "$formatted Pts",
                            key: ValueKey<bool>(isBalanceVisible),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          )
                          : Text(
                            "*********",
                            key: ValueKey<bool>(isBalanceVisible),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isBalanceVisible =
                          !isBalanceVisible; // Inverser la visibilité
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isBalanceVisible
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Barre de progression
            // ProgressionBarWidget(),
          ],
        ),
      );
    });
  }
}
