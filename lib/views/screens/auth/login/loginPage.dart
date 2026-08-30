import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:minchapro/utils/appTheme.dart';
import 'package:minchapro/utils/navigation_service.dart';

import '../../../../viewModels/login/loginViewmModel.dart';
import '../forgetPassword/forgetPassword.dart';
import '../register/chooseRegisterType.dart';

class LoginPageScreen extends StatelessWidget {
  // Initialisation du ViewModel avec Get.put
  final LoginViewModel loginViewModel = Get.put(LoginViewModel());
  // Paramètre pour indiquer si l'utilisateur vient de s'inscrire
  final bool fromRegistration;

  LoginPageScreen({super.key, this.fromRegistration = false});

  @override
  Widget build(BuildContext context) {
    // Afficher un message si l'utilisateur vient de s'inscrire
    if (fromRegistration) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Votre compte est en cours d'analyse. Vous pourrez vous connecter dès qu'il sera validé.",
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: AppTheme.color.primaryColor,
            duration: Duration(seconds: 5),
            behavior: SnackBarBehavior.floating,
          ),
        );
      });
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          "Connexion",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              // Logo avec animation de fade
              Center(
                child: Hero(
                  tag: 'app_logo',
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.color.primaryColor.withOpacity(0.05),
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(
                      AppTheme.asset.logo2,
                      height: 120,
                      width: 120,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stack) {
                        return Icon(
                          Icons.apartment_rounded,
                          size: 100,
                          color: AppTheme.color.primaryColor,
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              // Titre et Sous-titre
              Text(
                "Bon retour !",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.color.secondaryColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Gérez vos biens immobiliers en toute simplicité.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 40),
              // Formulaire
              _buildInputField(
                label: "Email ou Téléphone",
                hint: "votre@email.com ou 0700000000",
                icon: Icons.person_outline_rounded,
                onChanged: loginViewModel.updateIdentifier,
              ),
              const SizedBox(height: 20),
              Obx(
                () => _buildInputField(
                  label: "Mot de passe",
                  hint: "••••••••",
                  icon: Icons.lock_outline_rounded,
                  obscureText: !loginViewModel.isPasswordVisible.value,
                  onChanged: loginViewModel.updatePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      loginViewModel.isPasswordVisible.value
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded,
                      color: AppTheme.color.primaryColor,
                    ),
                    onPressed: loginViewModel.togglePasswordVisibility,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Mot de passe oublié
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed:
                      () => routeAnimation(context, ForgetPasswordPage()),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.color.primaryColor,
                    padding: EdgeInsets.zero,
                  ),
                  child: const Text(
                    "Mot de passe oublié ?",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Bouton Se connecter
              Obx(
                () => ElevatedButton(
                  onPressed:
                      loginViewModel.isLoading.value
                          ? null
                          : () => loginViewModel.login(
                            loginViewModel.identifier.value,
                            loginViewModel.password.value,
                          ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.color.primaryColor,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey[300],
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    elevation: 2,
                    shadowColor: AppTheme.color.primaryColor.withOpacity(0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child:
                      loginViewModel.isLoading.value
                          ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                          : const Text(
                            "Se connecter",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                ),
              ),
              const SizedBox(height: 40),
              // Lien d'inscription
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Nouveau sur Mincha ? ",
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  GestureDetector(
                    onTap: () => routeAnimation(context, ChooseRegisterType()),
                    child: Text(
                      "Créer un compte",
                      style: TextStyle(
                        color: AppTheme.color.primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required IconData icon,
    required Function(String) onChanged,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            onChanged: onChanged,
            obscureText: obscureText,
            style: const TextStyle(fontSize: 16),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey[400], fontSize: 15),
              prefixIcon: Icon(
                icon,
                color: AppTheme.color.primaryColor,
                size: 22,
              ),
              suffixIcon: suffixIcon,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.grey[200]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.grey[200]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: AppTheme.color.primaryColor,
                  width: 1.5,
                ),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
