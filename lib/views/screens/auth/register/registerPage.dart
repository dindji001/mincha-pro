import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../models/doctypeModel/doctypeModel.dart';
import '../../../../utils/appTheme.dart';
import '../../../../viewModels/register/registerViewModel.dart';
import 'package:minchapro/views/screens/setting/legalMentionsPage.dart';
import 'package:minchapro/views/screens/setting/privacyPolicyPage.dart';
import 'package:minchapro/views/screens/setting/termsOfServicePage.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  late final RegisterViewModels controller;

  @override
  void initState() {
    super.initState();
    controller =
        Get.isRegistered<RegisterViewModels>()
            ? Get.find<RegisterViewModels>()
            : Get.put(RegisterViewModels());
    controller.stepIndex.value = 0;
  }

  @override
  void dispose() {
    if (Get.isRegistered<RegisterViewModels>()) {
      Get.delete<RegisterViewModels>();
    }
    super.dispose();
  }

  Future<void> _pickSelfie() async {
    await controller.pickImageFromCamera('selfie');
    if (mounted) setState(() {});
  }

  Future<void> _pickRecto() async {
    controller.showPicker(context, 'recto');
  }

  Future<void> _pickVerso() async {
    controller.showPicker(context, 'verso');
  }

  bool _validateStep(int step) {
    switch (step) {
      case 0:
        if (controller.selectedUserType.value == null) {
          Get.snackbar(
            'Erreur',
            "Veuillez sélectionner votre type d'utilisateur.",
          );
          return false;
        }
        return true;
      case 1:
        return controller.validateForm();
      case 2:
        if (!controller.validatePasswordForm()) return false;
        if (controller.selfieImage.value == null) {
          Get.snackbar('Erreur', 'Veuillez ajouter une photo selfie.');
          return false;
        }
        if (!controller.acceptedLegal.value) {
          Get.snackbar(
            'Erreur',
            "Veuillez accepter la Politique de confidentialité, les Conditions d'utilisation et les Mentions légales.",
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return false;
        }
        return true;
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double safeTop = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Obx(() {
        final int step = controller.stepIndex.value.clamp(0, 2);
        final bool isLast = step == 2;
        final double progress = (step + 1) / 3;

        return Column(
          children: [
            // Header personnalisé
            Container(
              padding: EdgeInsets.fromLTRB(20, safeTop + 10, 20, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          onPressed: () {
                            if (step == 0) {
                              Get.back();
                            } else {
                              controller.stepIndex.value = (step - 1).clamp(
                                0,
                                2,
                              );
                            }
                          },
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 20,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Création de compte',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40), // Pour équilibrer le titre
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Barre de progression moderne
                  Row(
                    children: [
                      _buildStepProgressItem(0, "Profil", step >= 0),
                      _buildProgressDivider(step >= 1),
                      _buildStepProgressItem(1, "Infos", step >= 1),
                      _buildProgressDivider(step >= 2),
                      _buildStepProgressItem(2, "Sécurité", step >= 2),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (
                    Widget child,
                    Animation<double> animation,
                  ) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.1, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: _buildStepContent(step),
                ),
              ),
            ),
            // Barre d'actions en bas
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  if (step > 0)
                    Expanded(
                      flex: 1,
                      child: OutlinedButton(
                        onPressed:
                            controller.isLoading.value
                                ? null
                                : () {
                                  controller.stepIndex.value = (step - 1).clamp(
                                    0,
                                    2,
                                  );
                                },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(color: Colors.grey[300]!),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'Retour',
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  if (step > 0) const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed:
                          controller.isLoading.value
                              ? null
                              : () async {
                                if (!_validateStep(step)) return;

                                if (isLast) {
                                  await controller.registerUser(context);
                                  return;
                                }
                                controller.stepIndex.value = (step + 1).clamp(
                                  0,
                                  2,
                                );
                              },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.color.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child:
                          controller.isLoading.value
                              ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                              : Text(
                                isLast
                                    ? 'Finaliser l\'inscription'
                                    : 'Continuer',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStepProgressItem(int index, String label, bool isCompleted) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color:
                  isCompleted ? AppTheme.color.primaryColor : Colors.grey[200],
              shape: BoxShape.circle,
              border:
                  isCompleted
                      ? null
                      : Border.all(color: Colors.grey[300]!, width: 1),
            ),
            child: Center(
              child:
                  isCompleted
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : Text(
                        "${index + 1}",
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isCompleted ? FontWeight.bold : FontWeight.w500,
              color:
                  isCompleted ? AppTheme.color.primaryColor : Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressDivider(bool isCompleted) {
    return Container(
      width: 40,
      height: 2,
      margin: const EdgeInsets.only(bottom: 18),
      color: isCompleted ? AppTheme.color.primaryColor : Colors.grey[200],
    );
  }

  Widget _buildStepContent(int step) {
    switch (step) {
      case 0:
        return Column(
          key: const ValueKey('step_0'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Type d'utilisateur",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              "Choisis ton profil pour personnaliser ton expérience.",
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 14),
            _buildUserTypeStep(),
          ],
        );
      case 1:
        return Column(
          key: const ValueKey('step_1'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informations',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              "Renseigne tes informations et ajoute tes documents.",
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 14),
            _buildInfoStep(),
          ],
        );
      case 2:
      default:
        return Column(
          key: const ValueKey('step_2'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Selfie & Sécurité',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              "Ajoute un selfie et protège ton compte avec un mot de passe.",
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 14),
            _buildSecurityStep(),
          ],
        );
    }
  }

  Widget _buildUserTypeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        ...controller.userTypes.map((t) {
          return Obx(() {
            final isSelected = controller.selectedUserType.value?.id == t.id;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                onTap: () => controller.selectedUserType.value = t,
                leading: CircleAvatar(
                  backgroundColor: t.color.withOpacity(0.15),
                  child: Icon(t.icon, color: t.color),
                ),
                title: Text(
                  t.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(t.description),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isSelected ? t.color : Colors.grey.shade300,
                    width: isSelected ? 2 : 1,
                  ),
                ),
              ),
            );
          });
        }),
      ],
    );
  }

  Widget _buildInfoStep() {
    return Form(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInputField(
            controller: controller.nomController,
            label: 'Nom',
            hint: 'Entrez votre nom',
            validator:
                (v) =>
                    (v == null || v.isEmpty) ? 'Le nom est obligatoire' : null,
          ),
          const SizedBox(height: 12),
          _buildInputField(
            controller: controller.prenomsController,
            label: 'Prénoms',
            hint: 'Entrez vos prénoms',
            validator:
                (v) =>
                    (v == null || v.isEmpty)
                        ? 'Les prénoms sont obligatoires'
                        : null,
          ),
          const SizedBox(height: 12),
          _buildInputField(
            controller: controller.telephoneController,
            label: 'Numéro de téléphone',
            hint: 'Entrez votre numéro',
            keyboardType: TextInputType.phone,
            validator:
                (v) =>
                    (v == null || v.isEmpty)
                        ? 'Le numéro est obligatoire'
                        : null,
          ),
          const SizedBox(height: 12),
          _buildInputField(
            controller: controller.emailController,
            label: 'Email',
            hint: 'Entrez votre adresse email',
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "L'email est obligatoire";
              }
              final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
              if (!emailRegex.hasMatch(value)) {
                return 'Entrez un email valide';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          _buildGenderSelector(),
          const SizedBox(height: 12),
          _buildDocumentTypeSelector(),
          const SizedBox(height: 12),
          _buildPhotoPicker(
            label: 'Image recto de la pièce',
            description: 'Ajoutez une photo du recto de votre pièce',
            onPick: _pickRecto,
            pickedFile: controller.rectoImage,
            icon: Icons.file_copy_rounded,
          ),
          const SizedBox(height: 12),
          _buildPhotoPicker(
            label: 'Image verso de la pièce',
            description: 'Ajoutez une photo du verso de votre pièce',
            onPick: _pickVerso,
            pickedFile: controller.versoImage,
            icon: Icons.file_copy_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityStep() {
    return Form(
      key: controller.passwordFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPhotoPicker(
            label: 'Photo selfie',
            description: 'Prenez une photo de vous-même',
            onPick: _pickSelfie,
            pickedFile: controller.selfieImage,
            icon: Icons.camera_alt_rounded,
            isSelfie: true,
          ),
          const SizedBox(height: 12),
          _buildPasswordField(
            controller: controller.passwordController,
            label: 'Mot de passe',
            hint: 'Entrez votre mot de passe',
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le mot de passe est obligatoire';
              }
              if (value.length < 6) {
                return 'Le mot de passe doit contenir au moins 6 caractères';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          _buildPasswordField(
            controller: controller.confirmPasswordController,
            label: 'Confirmer le mot de passe',
            hint: 'Confirmez votre mot de passe',
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'La confirmation du mot de passe est obligatoire';
              }
              if (value != controller.passwordController.text) {
                return 'Les mots de passe ne correspondent pas';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          _buildLegalAcceptance(),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String? Function(String?) validator,
  }) {
    final isObscured = true.obs;

    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            obscureText: isObscured.value,
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  isObscured.value ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () => isObscured.value = !isObscured.value,
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildGenderSelector() {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sexe',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value:
                controller.selectedGender.value.isEmpty
                    ? null
                    : controller.selectedGender.value,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            items: const [
              DropdownMenuItem(value: 'Masculin', child: Text('Masculin')),
              DropdownMenuItem(value: 'Féminin', child: Text('Féminin')),
              DropdownMenuItem(value: 'Autre', child: Text('Autre')),
            ],
            onChanged: (value) {
              if (value != null) controller.selectedGender.value = value;
            },
          ),
        ],
      );
    });
  }

  Widget _buildDocumentTypeSelector() {
    return Obx(() {
      final documentTypes = controller.documentTypes;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Type de document',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<DocType>(
            value: controller.selectedDocType.value,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            items:
                documentTypes
                    .map(
                      (type) => DropdownMenuItem<DocType>(
                        value: type,
                        child: Text(type.accountDocTypeName),
                      ),
                    )
                    .toList(),
            onChanged: (value) {
              if (value != null) controller.selectDocumentType(value);
            },
          ),
        ],
      );
    });
  }

  Widget _buildPhotoPicker({
    required String label,
    required String description,
    required Future<void> Function() onPick,
    required Rxn<XFile> pickedFile,
    required IconData icon,
    bool isSelfie = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Obx(() {
          return GestureDetector(
            onTap: () async {
              await onPick();
            },
            child: Container(
              width: double.infinity,
              height: 160,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey[100],
              ),
              child:
                  pickedFile.value == null
                      ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, size: 40, color: Colors.grey[700]),
                          const SizedBox(height: 8),
                          Text(
                            description,
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      )
                      : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(pickedFile.value!.path),
                          fit: BoxFit.cover,
                          width: double.infinity,
                          cacheWidth: isSelfie ? 800 : 1200,
                          cacheHeight: isSelfie ? 800 : 1200,
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Text(
                                "Erreur de chargement de l'image",
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                            );
                          },
                        ),
                      ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildLegalAcceptance() {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CheckboxListTile(
            value: controller.acceptedLegal.value,
            onChanged: (value) {
              controller.acceptedLegal.value = value ?? false;
            },
            title: const Text(
              "J'accepte les documents légaux",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
          if (!controller.acceptedLegal.value)
            Text(
              "Obligatoire pour continuer",
              style: TextStyle(color: Colors.red.shade700, fontSize: 12),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              _legalLink('Politique de confidentialité', () {
                Get.to(() => PrivacyPolicyPage());
              }),
              _legalLink("Conditions d'utilisation", () {
                Get.to(() => TermsOfServicePage());
              }),
              _legalLink('Mentions légales', () {
                Get.to(() => LegalMentionsPage());
              }),
            ],
          ),
        ],
      );
    });
  }

  Widget _legalLink(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          color: AppTheme.color.primaryColor,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
