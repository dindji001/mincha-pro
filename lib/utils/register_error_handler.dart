import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../views/widgets/auth/register_error_widget.dart';

class RegisterErrorHandler {
  // Gérer spécifiquement l'erreur "checkDuplicatAccount"
  static void handleRegisterResponse(
    Map<String, dynamic> response, {
    VoidCallback? onRetry,
  }) {
    // Récupérer le message du serveur
    final message = response['message']?.toString() ?? '';
    final userMessage = response['userMessage']?.toString();
    final success = response['success'] == true;

    if (success) {
      // Inscription réussie
      Get.snackbar(
        'Inscription réussie ! 🎉',
        'Bienvenue sur Mincha Pro',
        backgroundColor: Colors.green.withValues(alpha: 0.9),
        colorText: Colors.white,
        icon: const Icon(Icons.check_circle, color: Colors.white),
        duration: const Duration(seconds: 3),
      );
      return;
    }

    // Gestion des erreurs spécifiques
    if (message.contains('checkDuplicatAccount')) {
      // Erreur spécifique du serveur
      showRegisterError(
        'Le serveur rencontre un problème technique temporaire.\n\nCette erreur est connue de notre équipe technique. Veuillez réessayer dans quelques minutes.\n\nSi le problème persiste, contactez-nous.',
        onRetry: onRetry,
      );
    } else if (message.toLowerCase().contains('email') &&
        message.toLowerCase().contains('exist')) {
      // Email déjà utilisé
      Get.dialog(
        AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.email, color: Colors.orange),
              const SizedBox(width: 8),
              const Text('Email déjà utilisé'),
            ],
          ),
          content: const Text(
            'Cette adresse email est déjà associée à un compte Mincha.\n\nVoulez-vous vous connecter à la place ?',
            style: TextStyle(height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                Get.back();
                Get.toNamed('/auth'); // Aller à la page de connexion
              },
              child: const Text('Se connecter'),
            ),
          ],
        ),
      );
    } else if (message.toLowerCase().contains('phone') &&
        message.toLowerCase().contains('exist')) {
      // Téléphone déjà utilisé
      Get.dialog(
        AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.phone, color: Colors.orange),
              const SizedBox(width: 8),
              const Text('Numéro déjà utilisé'),
            ],
          ),
          content: const Text(
            'Ce numéro de téléphone est déjà associé à un compte Mincha.\n\nVoulez-vous vous connecter à la place ?',
            style: TextStyle(height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                Get.back();
                Get.toNamed('/auth'); // Aller à la page de connexion
              },
              child: const Text('Se connecter'),
            ),
          ],
        ),
      );
    } else {
      // Autres erreurs - utiliser le message personnalisé s'il existe
      final displayMessage = userMessage ?? message;
      showRegisterError(displayMessage, onRetry: onRetry);
    }
  }

  // Méthode pour gérer les erreurs de validation des fichiers
  static void handleFileValidationError(String error) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.photo_camera, color: Colors.orange),
            const SizedBox(width: 8),
            const Text('Photos requises'),
          ],
        ),
        content: Text(
          error.contains('selfie')
              ? 'Veuillez prendre une photo de votre visage (selfie) pour vérifier votre identité.'
              : error.contains('recto')
              ? 'Veuillez photographier le recto (avant) de votre carte d\'identité.'
              : error.contains('verso')
              ? 'Veuillez photographier le verso (arrière) de votre carte d\'identité.'
              : 'Toutes les photos d\'identité sont requises pour créer votre compte Mincha.',
          style: const TextStyle(height: 1.4),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Get.back(),
            child: const Text('Compris'),
          ),
        ],
      ),
    );
  }
}
