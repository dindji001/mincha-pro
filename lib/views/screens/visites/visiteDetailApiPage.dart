import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../../../models/annoncement/annoncementModal.dart';
import '../../../models/visite/visiteApiModel.dart';
import '../../../utils/appTheme.dart';
import '../../../utils/app_constants.dart';
import '../../../viewModels/annoncement/myAnnouncementsViewModel.dart';
import '../../../viewModels/visite/visiteApiViewModel.dart';
import '../../../viewModels/balance/balanceViewModel.dart';
import '../../../services/visite/visiteService.dart';
import '../chat/chatPage.dart';

class VisiteDetailApiPage extends StatefulWidget {
  final VisiteApi visite;
  final String accountToken;

  const VisiteDetailApiPage({
    super.key,
    required this.visite,
    required this.accountToken,
  });

  @override
  State<VisiteDetailApiPage> createState() => _VisiteDetailApiPageState();
}

class _VisiteDetailApiPageState extends State<VisiteDetailApiPage> {
  late final MyAnnouncementsViewModel _annViewModel;
  late final BalanceViewModel _balanceVM;
  int _currentImageIndex = 0;
  bool _isUnlocking = false;
  late VisiteApi _currentVisite;

  @override
  void initState() {
    super.initState();
    _annViewModel = Get.put(MyAnnouncementsViewModel());
    _balanceVM = Get.find<BalanceViewModel>();
    _currentVisite = widget.visite;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAnnouncement();
      // _guardAccessByPoints();
    });
  }

  Future<void> _unlockContact() async {
    if (_isUnlocking) return;

    final confirmed =
        await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text("Débloquer le contact"),
                content: const Text(
                  "Le déblocage du contact coûte 500 points. Voulez-vous continuer ?",
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text("Annuler"),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.color.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("Débloquer (500 pts)"),
                  ),
                ],
              ),
        ) ??
        false;

    if (!confirmed) return;

    setState(() => _isUnlocking = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('accountToken') ?? '';

      final result = await VisiteService.unlockContact(
        _currentVisite.visitId,
        token,
      );

      if (result['statutcode'] == 1) {
        final updatedVisite = _currentVisite.copyWith(
          visitorPhone: result['contact'] ?? _currentVisite.visitorPhone,
          isContactUnlocked: true,
        );

        setState(() {
          _currentVisite = updatedVisite;
        });

        // Mettre à jour dans le ViewModel global pour persister le déblocage même au refresh
        if (Get.isRegistered<VisiteApiViewModel>()) {
          final visVM = Get.find<VisiteApiViewModel>();
          final idx = visVM.visits.indexWhere(
            (v) => v.visitId == _currentVisite.visitId,
          );
          if (idx != -1) {
            visVM.visits[idx] = updatedVisite;
            VisiteService.saveVisitsToCache(visVM.visits);
            visVM.applyFilter(visVM.selectedStatus.value);
          }
        }

        // Mettre à jour le solde dans le ViewModel
        _balanceVM.loadBalance();

        Get.snackbar(
          "Succès",
          "Contact débloqué avec succès",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          "Erreur",
          result['message'] ?? "Impossible de débloquer le contact",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Erreur",
        "Une erreur est survenue",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() => _isUnlocking = false);
    }
  }

  Future<void> _loadAnnouncement() async {
    final annId = widget.visite.announcementId;
    if (annId == 0) return;
    final prefs = await SharedPreferences.getInstance();
    final userToken = prefs.getString('userToken') ?? '';
    await _annViewModel.fetchAnnouncementByIdWithTokens(
      annId,
      widget.accountToken,
      userToken,
    );
  }

  // Future<void> _guardAccessByPoints() async {
  // Suppression du débit automatique de points lors de la consultation d'une visite.
  // L'agent peut désormais voir les détails de base sans frais.
  // Les points ne seront débités que lors du déblocage explicite des coordonnées.
  // }

  void _showRechargeSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Points insuffisants",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                "Rechargez vos points pour consulter les détails des visites.",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _payOption("Orange Money"),
                  _payOption("Wave"),
                  _payOption("MTN Money"),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Contactez l’administrateur pour recharger votre compte",
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
                  icon: const Icon(Icons.support_agent),
                  label: const Text("Contacter l’administrateur"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _payOption(String label) {
    return OutlinedButton.icon(
      onPressed: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Procéder au paiement via $label")),
        );
      },
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: const StadiumBorder(),
      ),
      icon: const Icon(Icons.account_balance_wallet, size: 18),
      label: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Déterminer la couleur en fonction du statut
    Color statusColor;
    switch (widget.visite.visitStatus) {
      case 'Acceptée':
        statusColor = Colors.green;
        break;
      case 'Refusée':
        statusColor = Colors.red;
        break;
      case 'Annulée':
        statusColor = Colors.grey;
        break;
      default:
        statusColor = Colors.orange;
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.color.textColor,
        title: const Text(
          "Détail de la visite",
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. En-tête de la visite (Statut et Date)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Statut de la visite",
                          style: TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: statusColor.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            _currentVisite.visitStatus,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 18,
                          color: AppTheme.color.primaryColor,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _formatDateLabel(
                              _currentVisite.visitDate,
                              _currentVisite.visitTime,
                            ),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 2. Actions rapides (Chat, Appel, Email)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Get.to(
                      () => ChatPage(
                        visitId: _currentVisite.visitId,
                        title:
                            _currentVisite.visitorName.isNotEmpty
                                ? _currentVisite.visitorName
                                : "Visiteur #${_currentVisite.visitId}",
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.color.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text(
                    "Ouvrir le chat sécurisé",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              if (!_currentVisite.isContactUnlocked)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isUnlocking ? null : _unlockContact,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.color.primaryColor,
                        side: BorderSide(color: AppTheme.color.primaryColor),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon:
                          _isUnlocking
                              ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                              : const Icon(Icons.lock_open, size: 20),
                      label: Text(
                        _isUnlocking
                            ? "Déblocage..."
                            : "Débloquer coordonnées (500 pts)",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed:
                          (_currentVisite.isContactUnlocked &&
                                  _currentVisite.visitorPhone.isNotEmpty)
                              ? () => _launchPhone(_currentVisite.visitorPhone)
                              : null,
                      style: OutlinedButton.styleFrom(
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        side: BorderSide(
                          color:
                              _currentVisite.isContactUnlocked
                                  ? Colors.green
                                  : Colors.grey.shade300,
                        ),
                        foregroundColor:
                            _currentVisite.isContactUnlocked
                                ? Colors.green
                                : Colors.grey,
                      ),
                      icon: const Icon(Icons.call, size: 18),
                      label: const Text("Appeler"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed:
                          (_currentVisite.isContactUnlocked &&
                                  _currentVisite.visitorEmail.isNotEmpty)
                              ? () => _launchEmail(_currentVisite.visitorEmail)
                              : null,
                      style: OutlinedButton.styleFrom(
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        side: BorderSide(
                          color:
                              _currentVisite.isContactUnlocked
                                  ? Colors.blue
                                  : Colors.grey.shade300,
                        ),
                        foregroundColor:
                            _currentVisite.isContactUnlocked
                                ? Colors.blue
                                : Colors.grey,
                      ),
                      icon: const Icon(Icons.email, size: 18),
                      label: const Text("Email"),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 3. Informations sur le visiteur (Toujours visible)
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            height: 36,
                            width: 36,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person_outline,
                              color: Colors.grey,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            "Informations sur le visiteur",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        Icons.badge_outlined,
                        "Nom",
                        _currentVisite.visitorName.isNotEmpty
                            ? _currentVisite.visitorName
                            : "Visiteur",
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        Icons.phone_outlined,
                        "Téléphone",
                        _currentVisite.visitorPhone,
                      ),
                      if (_currentVisite.visitorEmail.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          Icons.email_outlined,
                          "Email",
                          _currentVisite.visitorEmail,
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 4. Détails du bien (Chargement asynchrone)
              const Text(
                "Détails du bien immobilier",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              GetX<MyAnnouncementsViewModel>(
                builder: (vm) {
                  if (vm.isLoading.value) {
                    return _buildDetailsSkeleton();
                  }
                  if (vm.errorMessage.isNotEmpty ||
                      vm.selectedAnnouncement.value == null) {
                    return Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, color: Colors.orange),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              vm.errorMessage.isNotEmpty
                                  ? "Note: ${vm.errorMessage.value}"
                                  : "Les détails de l'annonce ne sont pas disponibles pour le moment.",
                              style: TextStyle(color: Colors.orange.shade900),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final ann = vm.selectedAnnouncement.value!;
                  final prop = ann.property;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 220,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.grey.shade200,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            if (prop.propertyPhotos.isNotEmpty)
                              CarouselSlider(
                                items:
                                    prop.propertyPhotos.map((p) {
                                      final url = _buildPhotoUrl(
                                        p.propertyPhotoName,
                                      );
                                      return Image.network(
                                        url,
                                        width: double.infinity,
                                        height: 220,
                                        fit: BoxFit.cover,
                                        errorBuilder: (
                                          context,
                                          error,
                                          stackTrace,
                                        ) {
                                          return Container(
                                            color: Colors.grey.shade200,
                                            child: const Center(
                                              child: Icon(
                                                Icons.image_not_supported,
                                                size: 48,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    }).toList(),
                                options: CarouselOptions(
                                  height: 220,
                                  viewportFraction: 1.0,
                                  enableInfiniteScroll: false,
                                  onPageChanged: (index, reason) {
                                    setState(() {
                                      _currentImageIndex = index;
                                    });
                                  },
                                ),
                              )
                            else
                              Center(
                                child: Icon(
                                  Icons.home_work,
                                  size: 64,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            if (prop.propertyPhotos.isNotEmpty)
                              Positioned(
                                bottom: 12,
                                right: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    "${_currentImageIndex + 1}/${prop.propertyPhotos.length}",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${prop.propertyType.propertyTypeName} • ${prop.propertyArea.toInt()} m²",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    size: 18,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      prop.ville.villeName,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              _buildPropertyStats(prop, ann),
                              const SizedBox(height: 16),
                              const Text(
                                "Description",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                ann.propertyDescription,
                                style: TextStyle(
                                  color: Colors.grey.shade800,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _buildPhotoUrl(String name) {
    if (name.startsWith('http')) return name;
    final base =
        Config.imgUrl.endsWith('/')
            ? Config.imgUrl.substring(0, Config.imgUrl.length - 1)
            : Config.imgUrl;
    final cleaned = name.replaceFirst(RegExp(r'^/?(?:uploads/)?'), '');
    return "$base/$cleaned";
  }

  // Afficher une boîte de dialogue de confirmation
  Future<void> _showConfirmationDialog(
    BuildContext context,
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
      _updateVisitStatus(context, widget.visite.visitId, newStatus);
    }
  }

  // Mettre à jour le statut d'une visite
  Future<void> _updateVisitStatus(
    BuildContext context,
    int visitId,
    String newStatus,
  ) async {
    try {
      final viewModel = Get.find<VisiteApiViewModel>();
      final success = await viewModel.updateVisitStatus(
        visitId,
        newStatus,
        widget.accountToken,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Statut de la visite mis à jour avec succès'),
            backgroundColor: Colors.green,
          ),
        );

        // Retourner à la page précédente
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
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

  String _formatDateLabel(String date, String time) {
    try {
      final cleanTime = time.replaceAll('h', ':');
      String cleanDate = date.trim();
      if (cleanDate.contains(' ')) {
        cleanDate = cleanDate.split(' ').first;
      } else if (cleanDate.contains('T')) {
        cleanDate = cleanDate.split('T').first;
      }
      final dt = DateTime.parse('$cleanDate $cleanTime');
      final d = DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(dt);
      final t = DateFormat('HH:mm', 'fr_FR').format(dt);
      return "Date de visite prévue le $d à $t";
    } catch (_) {
      return "Date de visite prévue le $date à $time";
    }
  }

  Future<void> _launchPhone(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    await launchUrl(uri);
  }

  Future<void> _launchEmail(String email) async {
    final uri = Uri(scheme: 'mailto', path: email);
    await launchUrl(uri);
  }

  Widget _buildDetailsSkeleton() {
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
          Container(height: 16, width: 160, color: Colors.grey.shade200),
          const SizedBox(height: 12),
          Container(height: 12, width: 220, color: Colors.grey.shade200),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(height: 12, width: 80, color: Colors.grey.shade200),
              const SizedBox(width: 12),
              Container(height: 12, width: 80, color: Colors.grey.shade200),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyStats(Property prop, Announcement ann) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _statChip(Icons.attach_money, "${ann.propertyPrice.toInt()} FCFA"),
        _statChip(Icons.square_foot, "${prop.propertyArea.toInt()} m²"),
        _statChip(Icons.bed, "${prop.bedroom} ch."),
        _statChip(Icons.bathtub, "${prop.bathroom} sdb"),
        _statChip(Icons.meeting_room, "${prop.livingRoom} salon"),
        _statChip(Icons.garage, "${prop.garagePlace} garage"),
        _statChip(Icons.stairs, prop.level.levelName),
        _statChip(Icons.place, prop.ville.villeName),
      ],
    );
  }

  Widget _statChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
