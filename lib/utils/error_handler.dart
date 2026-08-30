import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/network/network_service.dart';
import '../utils/user_messages.dart';

class ErrorHandler {
  // Méthode pour gérer les erreurs de conversion JSON
  static void handleJsonError(dynamic error, dynamic json, {String? context}) {
    final errorMessage = "Erreur de conversion JSON${context != null ? ' dans $context' : ''}: $error";
    log(errorMessage);
    log("JSON problématique: $json");
    log(StackTrace.current.toString());
    
    // Afficher une notification à l'utilisateur
    Get.snackbar(
      "Erreur de données",
      "Une erreur s'est produite lors du traitement des données.",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: Duration(seconds: 5),
    );
  }
  
  // Méthode pour gérer les erreurs réseau
  static void handleNetworkError(dynamic error, {String? context}) {
    final errorMessage = "Erreur réseau${context != null ? ' dans $context' : ''}: $error";
    log(errorMessage);
    log(StackTrace.current.toString());
    
    // Détecter l'état réel du réseau et adapter le message
    final isOnline = NetworkService.instance.isConnected;
    if (!isOnline) {
      Get.snackbar(
        UserMessages.noConnection,
        UserMessages.noConnectionDesc,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.9),
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
      return;
    }

    // En ligne mais erreur => message technique plus précis
    final mapped = UserMessages.getErrorWithSolution(error.toString());
    Get.snackbar(
      mapped['title'] ?? 'Problème technique',
      mapped['message'] ?? 'Nos serveurs rencontrent des difficultés',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.orange.withValues(alpha: 0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 5),
    );
  }
  
  // Méthode pour gérer les erreurs générales
  static void handleGeneralError(dynamic error, {String? context}) {
    final errorMessage = "Erreur${context != null ? ' dans $context' : ''}: $error";
    log(errorMessage);
    log(StackTrace.current.toString());
    
    // Afficher une notification à l'utilisateur
    Get.snackbar(
      "Erreur",
      "Une erreur inattendue s'est produite. Veuillez réessayer.",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: Duration(seconds: 5),
    );
  }
}
