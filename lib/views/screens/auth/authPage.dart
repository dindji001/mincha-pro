import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:minchapro/utils/appTheme.dart';
import 'package:minchapro/views/screens/auth/login/loginPage.dart';
import 'package:minchapro/views/screens/auth/register/registerPage.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo ou image
              Image.asset(
                'assets/images/logoApp.png', // Assurez-vous que ce chemin est correct
                height: 120,
              ),
              const SizedBox(height: 40),

              // Titre
              Text(
                "Bienvenue sur MinchaPro",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.color.primaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),

              // Sous-titre
              Text(
                "Connectez-vous ou créez un compte pour continuer",
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 60),

              // Bouton de connexion
              ElevatedButton(
                onPressed: () {
                  Get.to(() => LoginPageScreen());
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.color.primaryColor,
                  minimumSize: Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "Se connecter",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Bouton d'inscription
              OutlinedButton(
                onPressed: () {
                  Get.to(() => const RegisterPage());
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                  side: BorderSide(color: AppTheme.color.primaryColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  "Créer un compte",
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.color.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
