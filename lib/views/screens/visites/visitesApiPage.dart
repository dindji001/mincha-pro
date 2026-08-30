import 'package:flutter/material.dart';
import 'dart:ui' show ImageFilter;
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../utils/appTheme.dart';
import '../../../viewModels/visite/visiteApiViewModel.dart';
import '../../../models/visite/visiteApiModel.dart';
import 'visiteDetailApiPage.dart';
import '../../../viewModels/balance/balanceViewModel.dart';
import 'visitesHistoryPage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/visite/visiteService.dart';

class VisitesApiPage extends StatefulWidget {
  final String accountToken;

  const VisitesApiPage({super.key, required this.accountToken});

  @override
  State<VisitesApiPage> createState() => _VisitesApiPageState();
}

class _VisitesApiPageState extends State<VisitesApiPage> {
  late final VisiteApiViewModel _viewModel;
  late final BalanceViewModel _balanceVM;

  @override
  void initState() {
    super.initState();
    _viewModel = Get.put(VisiteApiViewModel());
    _balanceVM =
        Get.isRegistered<BalanceViewModel>()
            ? Get.find<BalanceViewModel>()
            : Get.put(BalanceViewModel());

    // Charger les visites après l'initialisation du widget
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadVisites();
    });
  }

  Future<void> _loadVisites() async {
    await _viewModel.fetchOwnerVisits(widget.accountToken);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.color.textColor,
        title: const Text(
          "Demandes de visite",
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) =>
                          VisitesHistoryPage(accountToken: widget.accountToken),
                ),
              );
            },
            icon: const Icon(Icons.history),
            tooltip: 'Historique',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (v) => _viewModel.setSearchQuery(v),
              decoration: InputDecoration(
                hintText: "Rechercher par titre, ville, téléphone…",
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Icons.search),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppTheme.color.primaryColor),
                ),
              ),
              textInputAction: TextInputAction.search,
            ),
          ),
          const SizedBox.shrink(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Obx(() {
              final isLocked = _balanceVM.balance.value <= 0;
              if (!isLocked) return const SizedBox.shrink();
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Consultez les visites gratuitement. Le déblocage des contacts directs reste payant.",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Colors.blue.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadVisites,
              child: Obx(() {
                if (_viewModel.isLoading.value) {
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: 6,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 16,
                              width: 160,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              height: 12,
                              width: 220,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(height: 1, color: Colors.grey.shade200),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Container(
                                  height: 12,
                                  width: 80,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  height: 12,
                                  width: 80,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }

                if (_viewModel.errorMessage.isNotEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Erreur: ${_viewModel.errorMessage.value}",
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _loadVisites,
                          child: const Text("Réessayer"),
                        ),
                      ],
                    ),
                  );
                }

                if (_viewModel.filteredVisits.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 96,
                          width: 96,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.event_busy,
                            size: 42,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _viewModel.selectedStatus.value == 'Tous'
                              ? "Aucune demande de visite"
                              : "Aucune visite avec le statut '${_viewModel.selectedStatus.value}'",
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _loadVisites,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.color.primaryColor,
                            foregroundColor: Colors.white,
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                          child: const Text("Actualiser"),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _viewModel.filteredVisits.length,
                  itemBuilder: (context, index) {
                    final visite = _viewModel.filteredVisits[index];
                    final isFirst = index == 0;
                    final prevDate =
                        isFirst
                            ? ''
                            : _viewModel.filteredVisits[index - 1].visitDate;
                    final needsHeader = isFirst || prevDate != visite.visitDate;
                    if (needsHeader) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDateHeader(visite.visitDate),
                          const SizedBox(height: 8),
                          _buildVisiteCard(visite),
                        ],
                      );
                    }
                    return _buildVisiteCard(visite);
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisiteCard(VisiteApi visite) {
    final isVisited = visite.isVisited;
    final statusColor = isVisited ? Colors.green : Colors.orange;

    final isLocked = _balanceVM.balance.value <= 0;
    return GestureDetector(
      onTap: () => _handleVisiteTap(visite, isLocked),
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.color.primaryColorFiltre,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.home_work,
                          color: AppTheme.color.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              visite.propertyTitle.isNotEmpty
                                  ? visite.propertyTitle
                                  : "Propriété",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today,
                                  size: 14,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _formatDateTime(
                                    visite.visitDate,
                                    visite.visitTime,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: statusColor),
                        ),
                        child: Text(
                          isVisited ? 'Lu' : 'Non lu',
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.place, size: 16, color: Colors.grey),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          "${visite.propertyAddress.isNotEmpty ? visite.propertyAddress : ''}${visite.propertyAddress.isNotEmpty && visite.propertyCity.isNotEmpty ? ', ' : ''}${visite.propertyCity}",
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(height: 1, color: Colors.grey.shade200),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.person,
                              size: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                visite.visitorName.isNotEmpty
                                    ? visite.visitorName
                                    : "Visiteur",
                                style: const TextStyle(fontSize: 13),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.call, size: 16, color: Colors.grey),
                          const SizedBox(width: 6),
                          Text(
                            visite.visitorPhone,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (visite.visitorEmail.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.email, size: 16, color: Colors.grey),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            visite.visitorEmail,
                            style: const TextStyle(fontSize: 13),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          if (isLocked) ...[
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Opacity(
                  opacity: 0.5,
                  child: ColoredBox(color: Colors.white),
                ),
              ),
            ),
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 3.0, sigmaY: 3.0),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Icon(Icons.lock, color: Colors.grey.shade500, size: 28),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDateHeader(String date) {
    String text;
    try {
      String cleanDate = date.trim();
      if (cleanDate.contains(' ')) {
        cleanDate = cleanDate.split(' ').first;
      } else if (cleanDate.contains('T')) {
        cleanDate = cleanDate.split('T').first;
      }
      final d = DateTime.parse('$cleanDate 00:00:00');
      text = DateFormat('EEEE d MMMM', 'fr_FR').format(d);
    } catch (_) {
      text = date;
    }
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 4.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.grey,
        ),
      ),
    );
  }

  String _formatDateTime(String date, String time) {
    try {
      final cleanTime = time.replaceAll('h', ':');
      String cleanDate = date.trim();
      if (cleanDate.contains(' ')) {
        cleanDate = cleanDate.split(' ').first;
      } else if (cleanDate.contains('T')) {
        cleanDate = cleanDate.split('T').first;
      }
      final dt = DateTime.parse('$cleanDate $cleanTime');
      return DateFormat('EEE d MMM • HH:mm', 'fr_FR').format(dt);
    } catch (_) {
      return '$date • $time';
    }
  }

  // Afficher une boîte de dialogue de confirmation
  Future<void> _showConfirmationDialog(
    VisiteApi visite,
    String newStatus,
    String message,
  ) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('Confirmation'),
                content: Text(message),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Annuler'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Confirmer'),
                  ),
                ],
              ),
        ) ??
        false;

    if (confirmed) {
      _updateVisitStatus(visite.visitId, newStatus);
    }
  }

  void _handleVisiteTap(VisiteApi visite, bool isLocked) {
    _viewModel.markVisited(visite.visitId);
    Get.to(
      () => VisiteDetailApiPage(
        visite: visite,
        accountToken: widget.accountToken,
      ),
      transition: Transition.rightToLeft,
    );
  }

  // Mettre à jour le statut d'une visite
  Future<void> _updateVisitStatus(int visitId, String newStatus) async {
    try {
      final success = await _viewModel.updateVisitStatus(
        visitId,
        newStatus,
        widget.accountToken,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Statut de la visite mis à jour avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Échec de la mise à jour du statut'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showRechargeSheet() {
    _balanceVM.selectedPack.value = null; // Reset selection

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
                  itemCount: _balanceVM.packs.length,
                  itemBuilder: (context, index) {
                    final pack = _balanceVM.packs[index];
                    return Obx(() {
                      final isSelected =
                          _balanceVM.selectedPack.value?.id == pack.id;
                      return GestureDetector(
                        onTap: () => _balanceVM.selectPack(pack),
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
                final isPackSelected = _balanceVM.selectedPack.value != null;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _payOption(
                      Icons.phone_android,
                      "Orange Money",
                      isPackSelected,
                    ),
                    _payOption(Icons.phone_android, "Wave", isPackSelected),
                    _payOption(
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
                    // Open support or contact admin logic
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

  Widget _payOption(IconData icon, String label, bool enabled) {
    return InkWell(
      onTap:
          !enabled
              ? null
              : () {
                final pack = _balanceVM.selectedPack.value;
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
