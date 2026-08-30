import 'dart:developer' show log;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:minchapro/utils/appTheme.dart';
import 'package:minchapro/services/notifications/fcm_token_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/auth/login/loginService.dart';

class LoginViewModel extends GetxController {
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();

  // Variables réactives
  var identifier = "".obs; // Identifiant (email ou téléphone)
  var password = "".obs; // Mot de passe
  var isPasswordVisible = false.obs; // Pour afficher ou masquer le mot de passe
  var isLoading = false.obs; // Indique si une action est en cours

  // Variables pour stocker les informations utilisateur
  String userName = ""; // Nom de l'utilisateur
  String userFirstName = ""; // Prénom de l'utilisateur
  String userPhone = ""; // Numéro de téléphone
  String userEmail = ""; // Adresse email

  // Instance du service
  final LoginService _loginService = LoginService();

  // Méthode pour mettre à jour l'identifiant
  void updateIdentifier(String value) {
    identifier.value = value.trim(); // Suppression des espaces inutiles
  }

  // Méthode pour mettre à jour le mot de passe
  void updatePassword(String value) {
    password.value = value.trim();
  }

  // Méthode pour afficher/masquer le mot de passe
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  // Méthode pour effectuer la connexion
  Future<void> login(String userPhoneOrEmail, String password) async {
    try {
      isLoading.value = true;

      // Vérifier que les champs ne sont pas vides
      if (userPhoneOrEmail.isEmpty || password.isEmpty) {
        _showSnackBar(
          message:
              "Les champs email/téléphone et mot de passe sont obligatoires.",
          isError: true,
        );
        return;
      }

      log('Tentative de connexion avec: $userPhoneOrEmail');

      // Appel au service de connexion
      final result = await _loginService.login(userPhoneOrEmail, password);

      // Log pour débogage
      log('Résultat de la connexion: $result');

      // Vérifier si la connexion a réussi
      if (result['success'] == true) {
        // Récupérer les tokens
        final userToken = result['userToken'];
        final accountToken = result['accountToken'];

        // Vérifier que les tokens existent
        if (userToken != null &&
            userToken.isNotEmpty &&
            accountToken != null &&
            accountToken.isNotEmpty) {
          // Stocker les tokens et informations utilisateur
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('userToken', userToken);
          await prefs.setString('accountToken', accountToken);
          if (result['user'] != null && result['user']['id'] != null) {
            await prefs.setInt('userId', (result['user']['id'] as num).toInt());
            await prefs.setInt('accountId', (result['user']['id'] as num).toInt()); // In Pro app, userId and accountId are often linked
          }
          await prefs.setString('userFirstname', result['userFirstname'] ?? '');
          await prefs.setString('userLastname', result['userLastname'] ?? '');
          await prefs.setString(
            'userPhoneNumber',
            result['userPhoneNumber'] ?? '',
          );
          await prefs.setString('userEmail', result['userEmail'] ?? '');
          await prefs.setString(
            'userProfilePhoto',
            result['userProfilePhoto'] ?? '',
          );
          await prefs.setInt(
            'lastLoginTimestamp',
            DateTime.now().millisecondsSinceEpoch,
          );
          await prefs.setInt(
            'lastActiveAt',
            DateTime.now().millisecondsSinceEpoch,
          );

          await FcmTokenService.instance.syncIfLoggedIn();

          // Mettre à jour les variables du ViewModel
          userName = result['userLastname'] ?? '';
          userFirstName = result['userFirstname'] ?? '';
          userPhone = result['userPhoneNumber'] ?? '';
          userEmail = result['userEmail'] ?? '';

          // Afficher un message de succès
          _showSnackBar(message: "Connexion réussie", isError: false);

          // Rediriger vers la page d'accueil
          Get.offAllNamed('/');
        } else {
          _showSnackBar(
            message: "Tokens d'authentification manquants",
            isError: true,
          );
        }
      } else {
        // Afficher le message d'erreur
        _showSnackBar(
          message: result['message'] ?? "Une erreur s'est produite",
          isError: true,
        );
      }
    } catch (e) {
      // Gérer les exceptions
      log("Exception lors de la connexion: $e");
      _showSnackBar(
        message: "Erreur: ${e.toString().replaceAll("Exception:", "")}",
        isError: true,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Méthode pour afficher les notifications
  void _showSnackBar({required String message, required bool isError}) {
    if (Get.context != null) {
      ScaffoldMessenger.of(Get.context!).showSnackBar(
        SnackBar(
          content: Text(message, style: TextStyle(color: Colors.white)),
          backgroundColor:
              isError ? Colors.redAccent : AppTheme.color.secondaryColor,
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 3),
        ),
      );
    } else {
      // Utiliser Get.snackbar si Get.context n'est pas disponible
      Get.snackbar(
        isError ? "Erreur" : "Succès",
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor:
            isError ? Colors.redAccent : AppTheme.color.secondaryColor,
        colorText: Colors.white,
        duration: Duration(seconds: 3),
      );
    }
  }

  // Méthode pour effacer les données utilisateur lors de la déconnexion
  void clearUserData() {
    userName = "";
    userFirstName = "";
    userPhone = "";
    userEmail = "";
    identifier.value = "";
    password.value = "";
    update();
  }
}
