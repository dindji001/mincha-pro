import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utils/user_messages.dart';
import '../../utils/appTheme.dart';

class ErrorService {
  static void showUserFriendlyError({
    required String originalError,
    String? title,
    VoidCallback? onRetry,
    bool showContactSupport = true,
  }) {
    final errorInfo = UserMessages.getErrorWithSolution(originalError);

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

            const SizedBox(height: 16),

            // Titre
            Text(
              title ?? errorInfo['title']!,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            // Message
            Text(
              errorInfo['message']!,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            // Boutons d'action
            Row(
              children: [
                if (onRetry != null) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Get.back();
                        onRetry();
                      },
                      icon: const Icon(Icons.refresh, size: 18),
                      label: Text(errorInfo['action']!),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.color.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],

                if (showContactSupport) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Get.back();
                        _showContactSupport();
                      },
                      icon: const Icon(Icons.support_agent, size: 18),
                      label: const Text('Support'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.color.primaryColor,
                        side: BorderSide(color: AppTheme.color.primaryColor),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 16),

            // Bouton fermer
            TextButton(
              onPressed: () => Get.back(),
              child: Text('Fermer', style: TextStyle(color: Colors.grey[600])),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  static void _launchWhatsApp() async {
    final whatsapp = UserMessages.supportWhatsApp.replaceAll(RegExp(r'\D'), '');
    final Uri whatsappUri = Uri.parse('https://wa.me/$whatsapp');

    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
      } else {
        Get.snackbar(
          'WhatsApp non disponible',
          'Contactez-nous sur WhatsApp: ${UserMessages.supportWhatsApp}',
          backgroundColor: Colors.orange.withValues(alpha: 0.9),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible d\'ouvrir WhatsApp',
        backgroundColor: Colors.red.withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    }
  }

  static void showNetworkError({VoidCallback? onRetry}) {
    Get.snackbar(
      'Pas de connexion',
      'Vérifiez votre connexion Internet et réessayez',
      icon: const Icon(Icons.wifi_off, color: Colors.white),
      backgroundColor: Colors.red.withValues(alpha: 0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 5),
      mainButton:
          onRetry != null
              ? TextButton(
                onPressed: () {
                  Get.back();
                  onRetry();
                },
                child: const Text(
                  'Réessayer',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
              : null,
      snackPosition: SnackPosition.TOP,
    );
  }

  static void showSuccessMessage(String message, {String? description}) {
    Get.snackbar(
      message,
      description ?? '',
      icon: const Icon(Icons.check_circle, color: Colors.white),
      backgroundColor: Colors.green.withValues(alpha: 0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      snackPosition: SnackPosition.TOP,
    );
  }

  static void showWarningMessage(String message, {String? description}) {
    Get.snackbar(
      message,
      description ?? '',
      icon: const Icon(Icons.warning, color: Colors.white),
      backgroundColor: Colors.orange.withValues(alpha: 0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
      snackPosition: SnackPosition.TOP,
    );
  }

  static void showLoadingError({
    required String action,
    VoidCallback? onRetry,
  }) {
    showUserFriendlyError(
      originalError: 'loading_error',
      title: 'Chargement impossible',
      onRetry: onRetry,
    );
  }

  static void showSaveError({required String item, VoidCallback? onRetry}) {
    showUserFriendlyError(
      originalError: 'save_error',
      title: 'Sauvegarde impossible',
      onRetry: onRetry,
    );
  }

  static void _showContactSupport() {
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
            // Logo support
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.color.primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.support_agent,
                size: 40,
                color: AppTheme.color.primaryColor,
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Contacter l\'équipe technique Mincha',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16),

            const Text(
              'Notre équipe technique est là pour vous aider !\nChoisissez votre moyen de contact préféré :',
              style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.4),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            // Options de contact
            _buildContactOption(
              icon: Icons.email,
              title: 'Email',
              subtitle: UserMessages.supportEmail,
              onTap: () => _launchEmail(),
            ),

            const SizedBox(height: 12),

            _buildContactOption(
              icon: Icons.phone,
              title: 'Téléphone',
              subtitle: UserMessages.supportPhone,
              onTap: () => _launchPhone(),
            ),

            const SizedBox(height: 12),

            _buildContactOption(
              icon: Icons.chat,
              title: 'WhatsApp',
              subtitle: UserMessages.supportWhatsApp,
              onTap: () => _launchWhatsApp(),
            ),

            const SizedBox(height: 12),

            _buildContactOption(
              icon: Icons.chat,
              title: 'Chat en direct',
              subtitle: 'Assistance immédiate',
              onTap: () => _showChatUnavailable(),
            ),

            const SizedBox(height: 20),

            TextButton(
              onPressed: () => Get.back(),
              child: const Text('Fermer'),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  static Widget _buildContactOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.color.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppTheme.color.primaryColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  static void _launchEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: UserMessages.supportEmail,
      query: 'subject=Support MINCHA PRO - Demande d\'aide',
    );

    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        Get.snackbar(
          'Email non disponible',
          'Copiez cette adresse: ${UserMessages.supportEmail}',
          backgroundColor: Colors.orange.withValues(alpha: 0.9),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible d\'ouvrir l\'email',
        backgroundColor: Colors.red.withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    }
  }

  static void _launchPhone() async {
    final Uri phoneUri = Uri(scheme: 'tel', path: UserMessages.supportPhone);

    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        Get.snackbar(
          'Téléphone non disponible',
          'Composez ce numéro: ${UserMessages.supportPhone}',
          backgroundColor: Colors.orange.withValues(alpha: 0.9),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible d\'ouvrir le téléphone',
        backgroundColor: Colors.red.withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    }
  }

  static void _showChatUnavailable() {
    Get.snackbar(
      'Chat temporairement indisponible',
      'Utilisez l\'email ou le téléphone pour nous joindre',
      icon: const Icon(Icons.info, color: Colors.white),
      backgroundColor: Colors.blue.withValues(alpha: 0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
    );
  }
}
