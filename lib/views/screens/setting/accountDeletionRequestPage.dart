import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../services/account_deletion/account_deletion_service.dart';
import '../../../services/auth/logout/logoutService.dart';
import '../../../utils/appTheme.dart';

class AccountDeletionRequestPage extends StatefulWidget {
  const AccountDeletionRequestPage({super.key});

  @override
  State<AccountDeletionRequestPage> createState() => _AccountDeletionRequestPageState();
}

class _AccountDeletionRequestPageState extends State<AccountDeletionRequestPage> {
  final TextEditingController _reasonController = TextEditingController();

  bool _loading = false;
  String _status = 'loading';
  String _adminComment = '';

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _loadStatus() async {
    setState(() {
      _loading = true;
      _status = 'loading';
    });

    final res = await AccountDeletionService.getStatus();

    final status = (res['status'] ?? 'none').toString();
    final comment = (res['adminComment'] ?? '').toString();

    setState(() {
      _loading = false;
      _status = status;
      _adminComment = comment;
    });
  }

  Future<void> _submitRequest() async {
    final reason = _reasonController.text.trim();

    setState(() {
      _loading = true;
    });

    final res = await AccountDeletionService.createRequest(reason: reason);

    setState(() {
      _loading = false;
    });

    if (res['statutcode'] == 1 || res['success'] == true) {
      await _loadStatus();
      Get.snackbar(
        'Demande envoyée',
        (res['message'] ?? 'Votre demande a été enregistrée.').toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    Get.snackbar(
      'Erreur',
      (res['message'] ?? 'Impossible d\'envoyer la demande.').toString(),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
    );
  }

  Widget _statusChip() {
    String label;
    Color bg;
    Color fg;

    if (_status == 'pending') {
      label = 'En attente';
      bg = Colors.orange.withOpacity(0.15);
      fg = Colors.orange.shade800;
    } else if (_status == 'approved') {
      label = 'Approuvée';
      bg = Colors.green.withOpacity(0.15);
      fg = Colors.green.shade800;
    } else if (_status == 'rejected') {
      label = 'Rejetée';
      bg = Colors.red.withOpacity(0.12);
      fg = Colors.red.shade700;
    } else if (_status == 'none') {
      label = 'Aucune demande';
      bg = Colors.grey.withOpacity(0.12);
      fg = Colors.grey.shade800;
    } else {
      label = 'Chargement...';
      bg = Colors.grey.withOpacity(0.12);
      fg = Colors.grey.shade800;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = !_loading && (_status == 'none' || _status == 'rejected');
    final isPending = _status == 'pending';
    final isApproved = _status == 'approved';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Suppression du compte',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppTheme.color.primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Statut',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                _statusChip(),
              ],
            ),
            const SizedBox(height: 10),
            if (_adminComment.isNotEmpty)
              Text(
                'Commentaire admin: $_adminComment',
                style: TextStyle(color: Colors.grey[700]),
              ),
            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withOpacity(0.2)),
              ),
              child: const Text(
                "Vous pouvez demander la suppression de votre compte. Après validation par l'administration, votre compte sera désactivé.",
                style: TextStyle(fontSize: 13, height: 1.35),
              ),
            ),

            const SizedBox(height: 18),
            TextField(
              controller: _reasonController,
              enabled: canSubmit,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Motif (optionnel)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: canSubmit ? _submitRequest : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(isPending ? 'Demande déjà envoyée' : 'Envoyer la demande'),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: _loading ? null : _loadStatus,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),

            const SizedBox(height: 14),
            if (isApproved)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading
                      ? null
                      : () {
                          LogoutService.showLogoutConfirmation(context);
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.color.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Se déconnecter'),
                ),
              ),

            const Spacer(),
            Text(
              'Si vous souhaitez une suppression définitive de vos données, contactez le support.',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
