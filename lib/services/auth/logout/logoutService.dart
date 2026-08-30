import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../views/screens/auth/authPage.dart';
import '../../../utils/appTheme.dart';

class LogoutService {
  // Méthode pour effacer les tokens et autres données de session
  static Future<bool> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Liste des clés à supprimer
      final keysToRemove = [
        'userToken', 
        'accountToken',
        'lastLoginTimestamp',
        'lastActiveAt',
        'userLastname',
        'userFirstname',
        'userPhoneNumber',
        'userEmail'
      ];
      
      // Supprimer chaque clé
      for (String key in keysToRemove) {
        await prefs.remove(key);
      }
      
      return true;
    } catch (e) {
      print("Erreur lors de la déconnexion: $e");
      return false;
    }
  }
  
  // Méthode pour afficher une boîte de dialogue de confirmation
  static void showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Déconnexion"),
          content: Text("Êtes-vous sûr de vouloir vous déconnecter ?"),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Fermer la boîte de dialogue
              },
              child: Text(
                "Annuler",
                style: TextStyle(color: Colors.grey[700]),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Fermer la boîte de dialogue
                
                // Afficher un indicateur de chargement
                Get.dialog(
                  Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.color.primaryColor,
                    ),
                  ),
                  barrierDismissible: false,
                );
                
                // Effectuer la déconnexion
                bool success = await logout();
                
                // Fermer l'indicateur de chargement
                Get.back();
                
                if (success) {
                  // Rediriger vers la page d'authentification
                  Get.offAll(() => AuthPage());
                  
                  // Afficher un message de succès
                  Get.snackbar(
                    "Déconnexion réussie",
                    "Vous avez été déconnecté avec succès",
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.green,
                    colorText: Colors.white,
                    duration: Duration(seconds: 3),
                  );
                } else {
                  // Afficher un message d'erreur
                  Get.snackbar(
                    "Erreur",
                    "Un problème est survenu lors de la déconnexion",
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.red,
                    colorText: Colors.white,
                    duration: Duration(seconds: 3),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.color.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                "Déconnexion",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
