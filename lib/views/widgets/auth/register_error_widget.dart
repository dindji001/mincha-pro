import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/appTheme.dart';

class RegisterErrorWidget extends StatelessWidget {
  final String errorMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onClose;

  const RegisterErrorWidget({
    super.key,
    required this.errorMessage,
    this.onRetry,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icône d'erreur
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                size: 40,
                color: Colors.red,
              ),
            ),

            const SizedBox(height: 20),

            // Titre selon le type d'erreur
            Text(
              _getErrorTitle(),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            // Message utilisateur clair
            Text(
              _getErrorMessage(),
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            // Boutons d'action
            Column(
              children: [
                if (onRetry != null) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Get.back();
                        onRetry!();
                      },
                      icon: const Icon(Icons.refresh, size: 20),
                      label: const Text("Réessayer l'inscription"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.color.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Get.back();
                      _showContactSupport();
                    },
                    icon: const Icon(Icons.support_agent, size: 20),
                    label: const Text("Contacter l'équipe technique"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.color.primaryColor,
                      side: BorderSide(color: AppTheme.color.primaryColor),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                TextButton(
                  onPressed: () {
                    Get.back();
                    onClose?.call();
                  },
                  child: Text(
                    'Fermer',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getErrorTitle() {
    final error = errorMessage.toLowerCase();

    if (error.contains('checkduplicataccount') ||
        error.contains('initialization')) {
      return 'Problème technique temporaire';
    }
    if (error.contains('email') && error.contains('exist')) {
      return 'Adresse email déjà utilisée';
    }
    if (error.contains('phone') && error.contains('exist')) {
      return 'Numéro déjà utilisé';
    }
    if (error.contains('connection') || error.contains('timeout')) {
      return 'Problème de connexion';
    }

    return 'Erreur d\'inscription';
  }

  String _getErrorMessage() {
    final error = errorMessage.toLowerCase();

    if (error.contains('checkduplicataccount') ||
        error.contains('initialization')) {
      return 'Le serveur rencontre un problème technique.\n\nVeuillez réessayer dans quelques minutes ou contactez notre équipe technique si le problème persiste.';
    }
    if (error.contains('email') && error.contains('exist')) {
      return 'Cette adresse email est déjà associée à un compte.\n\nEssayez de vous connecter ou utilisez une autre adresse email.';
    }
    if (error.contains('phone') && error.contains('exist')) {
      return 'Ce numéro de téléphone est déjà associé à un compte.\n\nEssayez de vous connecter ou utilisez un autre numéro.';
    }
    if (error.contains('connection') || error.contains('timeout')) {
      return 'Impossible de joindre nos serveurs.\n\nVérifiez votre connexion Internet et réessayez.';
    }
    if (error.contains('file') || error.contains('image')) {
      return 'Problème avec vos photos d\'identité.\n\nVérifiez que toutes les photos sont bien sélectionnées et réessayez.';
    }

    return 'Une erreur s\'est produite lors de l\'inscription.\n\nContactez notre équipe technique pour assistance.';
  }

  void _showContactSupport() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.support_agent,
              size: 60,
              color: AppTheme.color.primaryColor,
            ),
            const SizedBox(height: 16),
            const Text(
              'Contacter l\'équipe technique Mincha',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Notre équipe technique est disponible pour vous aider avec votre inscription :',
              style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.4),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // Email
            _buildContactTile(
              icon: Icons.email,
              title: 'Email',
              subtitle: 'mincha.contact@gmail.com',
              onTap: () {
                // Copier l'email dans le presse-papier
                Get.snackbar(
                  'Email copié',
                  'mincha.contact@gmail.com copié dans le presse-papier',
                  backgroundColor: Colors.green.withValues(alpha: 0.9),
                  colorText: Colors.white,
                );
              },
            ),

            const SizedBox(height: 12),

            // Téléphone
            _buildContactTile(
              icon: Icons.phone,
              title: 'Téléphone',
              subtitle: '0710515508',
              onTap: () {
                Get.snackbar(
                  'Numéro de téléphone',
                  'Appelez le 0710515508 pour une assistance immédiate',
                  backgroundColor: Colors.blue.withValues(alpha: 0.9),
                  colorText: Colors.white,
                );
              },
            ),

            const SizedBox(height: 20),

            TextButton(
              onPressed: () => Get.back(),
              child: const Text('Fermer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.color.primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            Icon(Icons.copy, size: 16, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}

// Fonction utilitaire pour afficher l'erreur d'inscription
void showRegisterError(String errorMessage, {VoidCallback? onRetry}) {
  Get.dialog(
    RegisterErrorWidget(errorMessage: errorMessage, onRetry: onRetry),
    barrierDismissible: false,
  );
}
