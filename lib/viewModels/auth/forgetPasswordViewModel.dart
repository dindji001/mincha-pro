import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:minchapro/services/auth/forgetPassword/forgetPasswordService.dart';

class ForgetPasswordViewModel extends GetxController {
  // Services
  final ForgetPasswordService _apiService = ForgetPasswordService();

  // Controllers pour les champs de texte
  final emailController = TextEditingController();
  final otpController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // États réactifs
  var isLoading = false.obs;
  var isEmailSent = false.obs; // Gère l'affichage de l'étape 1 ou 2

  /// Envoie une demande au backend pour recevoir un code de réinitialisation par e-mail.
  Future<void> sendResetEmail() async {
    if (emailController.text.isEmpty || !GetUtils.isEmail(emailController.text)) {
      Get.snackbar("Erreur", "Veuillez entrer une adresse email valide",
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      final result = await _apiService.forgotPassword(emailController.text);

      if (result['success']) {
        isEmailSent.value = true; // Passe à l'étape de saisie de l'OTP
        Get.snackbar("Succès", result['message'],
            backgroundColor: Colors.green, colorText: Colors.white);
      } else {
        Get.snackbar("Erreur", result['message'],
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Envoie le code OTP et le nouveau mot de passe pour finaliser la réinitialisation.
  Future<void> resetPassword() async {
    if (otpController.text.isEmpty ||
        newPasswordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      Get.snackbar("Erreur", "Tous les champs sont obligatoires",
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    if (newPasswordController.text != confirmPasswordController.text) {
      Get.snackbar("Erreur", "Les mots de passe ne correspondent pas",
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      final result = await _apiService.resetPassword(
        emailController.text,
        otpController.text,
        newPasswordController.text,
      );

      if (result['success']) {
        Get.snackbar("Succès", result['message'],
            backgroundColor: Colors.green, colorText: Colors.white);
        Get.back(); // Retourne à la page de connexion après succès
      } else {
        Get.snackbar("Erreur", result['message'],
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    // Libère les ressources des controllers
    emailController.dispose();
    otpController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
