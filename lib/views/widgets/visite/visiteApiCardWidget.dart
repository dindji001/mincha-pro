import 'package:flutter/material.dart';
import 'dart:developer';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import '../../../models/visite/visiteApiModel.dart';
import '../../../utils/appTheme.dart';
import '../../screens/visites/visiteDetailApiPage.dart';
import 'dart:ui' show ImageFilter;
import '../../../viewModels/balance/balanceViewModel.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../viewModels/visite/visiteApiViewModel.dart';
import '../../../services/visite/visiteService.dart';

class VisiteApiCard extends StatelessWidget {
  final VisiteApi visite;
  final String accountToken;

  const VisiteApiCard({
    super.key,
    required this.visite,
    required this.accountToken,
  });

  @override
  Widget build(BuildContext context) {
    final balanceVM =
        Get.isRegistered<BalanceViewModel>()
            ? Get.find<BalanceViewModel>()
            : Get.put(BalanceViewModel());
    // Formater la date et l'heure
    final dateFormat = DateFormat('dd/MM/yyyy');
    final timeFormat = DateFormat('HH:mm');

    // Nettoyer l'heure si elle contient un 'h' (ex: 10h00 -> 10:00)
    final cleanTime = visite.visitTime.replaceAll('h', ':');

    // Extraire uniquement la partie date si visitDate contient une heure (ex: "2026-03-30 00:00:00")
    String cleanDate = visite.visitDate;
    if (cleanDate.contains(' ')) {
      cleanDate = cleanDate.split(' ').first;
    } else if (cleanDate.contains('T')) {
      cleanDate = cleanDate.split('T').first;
    }

    DateTime visitDate;
    try {
      visitDate = DateTime.parse('$cleanDate $cleanTime');
    } catch (e) {
      log("Erreur parsing date visite: $cleanDate $cleanTime - $e");
      // Fallback sur la date brute ou maintenant
      visitDate = DateTime.tryParse(visite.visitDate) ?? DateTime.now();
    }

    final formattedDate = dateFormat.format(visitDate);
    final formattedTime = timeFormat.format(visitDate);

    final isVisited = visite.isVisited;
    final statusColor = isVisited ? Colors.green : Colors.orange;

    return Card(
      margin: const EdgeInsets.all(8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          // Plus de débit de points lors de la consultation.
          // On marque simplement comme visité localement.
          if (!isVisited) {
            if (Get.isRegistered<VisiteApiViewModel>()) {
              final vm = Get.find<VisiteApiViewModel>();
              vm.markVisited(visite.visitId);
            }
          }

          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => VisiteDetailApiPage(
                    visite: visite,
                    accountToken: accountToken,
                  ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Titre du bien
              Text(
                visite.propertyTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 8),

              // Adresse et ville
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: AppTheme.color.primaryColor,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${visite.propertyAddress} • ${visite.propertyCity}',
                      style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Date et heure
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: AppTheme.color.primaryColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$formattedDate à $formattedTime',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Visiteur
              Row(
                children: [
                  Icon(
                    Icons.person,
                    size: 16,
                    color: AppTheme.color.primaryColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    visite.visitorName,
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Lu / Non lu
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: statusColor.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  isVisited ? 'Lu' : 'Non lu',
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRechargeSheet(BuildContext context) {
    final balanceVM = Get.find<BalanceViewModel>();
    balanceVM.selectedPack.value = null; // Reset selection

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            top: 20,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Recharger des points",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const Text(
                "Choisissez un pack pour booster votre activité.",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),

              // Liste des packs
              SizedBox(
                height: 160,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: balanceVM.packs.length,
                  itemBuilder: (context, index) {
                    final pack = balanceVM.packs[index];
                    return Obx(() {
                      final isSelected =
                          balanceVM.selectedPack.value?.id == pack.id;
                      return GestureDetector(
                        onTap: () => balanceVM.selectPack(pack),
                        child: Container(
                          width: 140,
                          margin: const EdgeInsets.only(
                            right: 12,
                            bottom: 8,
                            top: 8,
                          ),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected ? pack.color : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color:
                                  isSelected
                                      ? pack.color
                                      : Colors.grey.shade300,
                              width: 2,
                            ),
                            boxShadow:
                                isSelected
                                    ? [
                                      BoxShadow(
                                        color: pack.color.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                    : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (pack.bonus != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        isSelected ? Colors.white : pack.color,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    pack.bonus!,
                                    style: TextStyle(
                                      color:
                                          isSelected
                                              ? pack.color
                                              : Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Text(
                                pack.name,
                                style: TextStyle(
                                  color:
                                      isSelected
                                          ? Colors.white
                                          : Colors.black87,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${pack.points} pts",
                                style: TextStyle(
                                  color:
                                      isSelected
                                          ? Colors.white.withOpacity(0.9)
                                          : Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                "${pack.price} FCFA",
                                style: TextStyle(
                                  color: isSelected ? Colors.white : pack.color,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    });
                  },
                ),
              ),

              const SizedBox(height: 24),
              const Text(
                "Mode de paiement",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Obx(() {
                final isPackSelected = balanceVM.selectedPack.value != null;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _payOption(
                      context,
                      Icons.phone_android,
                      "Orange Money",
                      isPackSelected,
                    ),
                    _payOption(
                      context,
                      Icons.phone_android,
                      "Wave",
                      isPackSelected,
                    ),
                    _payOption(
                      context,
                      Icons.phone_android,
                      "MTN Money",
                      isPackSelected,
                    ),
                  ],
                );
              }),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.help_outline),
                  label: const Text("Besoin d'aide ? Contacter le support"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _payOption(
    BuildContext context,
    IconData icon,
    String label,
    bool enabled,
  ) {
    return InkWell(
      onTap:
          !enabled
              ? null
              : () {
                final balanceVM = Get.find<BalanceViewModel>();
                final pack = balanceVM.selectedPack.value;
                Navigator.pop(context);
                Get.snackbar(
                  "Paiement en cours",
                  "Initialisation du paiement de ${pack?.price} FCFA via $label...",
                  backgroundColor: AppTheme.color.primaryColor,
                  colorText: Colors.white,
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
      child: Opacity(
        opacity: enabled ? 1.0 : 0.5,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: AppTheme.color.primaryColor),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}
