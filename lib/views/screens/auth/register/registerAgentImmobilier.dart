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

class RegisterAgentImmobilier extends StatefulWidget {
  final String typeUser;
  const RegisterAgentImmobilier({super.key, required this.typeUser});

  @override
  _RegisterAgentImmobilierState createState() =>
      _RegisterAgentImmobilierState();
}

class _RegisterAgentImmobilierState extends State<RegisterAgentImmobilier> {
  final RegisterViewModels controller = Get.put(RegisterViewModels());
  int currentStep = 0; // 0 pour Étape 1, 1 pour Étape 2

  @override
  void initState() {
    super.initState();
    // Charger les types de documents au démarrage
    controller.loadDocumentTypes();

    // Définir le type d'utilisateur
    controller.setUserTypeFromString(widget.typeUser);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Enregistrement ${widget.typeUser}",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body:
          currentStep == 0
              ? _buildStepOne()
              : currentStep == 1
              ? _buildStepTwo()
              : _buildStepThree(),
    );
  }

  Widget _buildStepOne() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10),
            _buildInputField(
              controller: controller.nomController,
              label: "Nom",
              hint: "Entrez votre nom",
              validator:
                  (value) => value!.isEmpty ? "Le nom est obligatoire" : null,
            ),
            SizedBox(height: 16),
            _buildInputField(
              controller: controller.prenomsController,
              label: "Prénoms",
              hint: "Entrez vos prénoms",
              validator:
                  (value) =>
                      value!.isEmpty ? "Les prénoms sont obligatoires" : null,
            ),
            SizedBox(height: 16),
            _buildInputField(
              controller: controller.telephoneController,
              label: "Numéro de téléphone",
              hint: "Entrez votre numéro",
              keyboardType: TextInputType.phone,
              validator:
                  (value) =>
                      value!.isEmpty ? "Le numéro est obligatoire" : null,
            ),
            SizedBox(height: 16),
            _buildInputField(
              controller: controller.emailController,
              label: "Email",
              hint: "Entrez votre adresse email",
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "L'email est obligatoire";
                }
                // Validation basique de l'email
                final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                if (!emailRegex.hasMatch(value)) {
                  return "Entrez un email valide";
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            // Ajout du sélecteur de sexe ici
            _buildGenderSelector(),
            SizedBox(height: 16),
            _buildDocumentTypeSelector(),
            SizedBox(height: 16),
            _buildPhotoPicker(
              label: "Image recto de la pièce",
              description: "Ajoutez une photo du recto de votre pièce",
              onPick: () => controller.showPicker(context, "recto"),
              pickedFile: controller.rectoImage,
              icon: Icons.file_copy_rounded,
              context: context,
            ),
            SizedBox(height: 16),
            _buildPhotoPicker(
              label: "Image verso de la pièce",
              description: "Ajoutez une photo du verso de votre pièce",
              onPick: () => controller.showPicker(context, "verso"),
              pickedFile: controller.versoImage,
              icon: Icons.file_copy_outlined,
              context: context,
            ),
            SizedBox(height: 32),
            Center(
              child: SizedBox(
                width: double.infinity, // Prend 100% de la largeur disponible
                child: ElevatedButton(
                  onPressed: () {
                    if (controller.validateForm()) {
                      setState(() {
                        currentStep = 1; // Passer à l'étape 2
                      });
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.color.primaryColor,
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    "Suivant",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepTwo() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20),
          _buildPhotoPicker(
            label: "Photo selfie",
            description: "Prenez une photo de vous-même",
            onPick: () => controller.showPicker(context, "selfie"),
            pickedFile: controller.selfieImage,
            icon: Icons.camera_alt_rounded,
            context: context,
          ),
          SizedBox(height: 32),
          Center(
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (controller.selfieImage.value != null) {
                    setState(() {
                      currentStep = 2; // Passer à l'étape 3
                    });
                  } else {
                    Get.snackbar(
                      "Erreur",
                      "Veuillez ajouter une photo selfie.",
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.color.primaryColor,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  "Suivant",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepThree() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Form(
        key: controller.passwordFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            _buildPasswordField(
              controller: controller.passwordController,
              label: "Mot de passe",
              hint: "Entrez votre mot de passe",
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Le mot de passe est obligatoire";
                }
                if (value.length < 6) {
                  return "Le mot de passe doit contenir au moins 6 caractères";
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildPasswordField(
              controller: controller.confirmPasswordController,
              label: "Confirmer le mot de passe",
              hint: "Confirmez votre mot de passe",
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "La confirmation du mot de passe est obligatoire";
                }
                if (value != controller.passwordController.text) {
                  return "Les mots de passe ne correspondent pas";
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildLegalAcceptance(),
            const SizedBox(height: 32),
            Center(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (controller.validatePasswordForm()) {
                      if (!controller.acceptedLegal.value) {
                        Get.snackbar(
                          "Erreur",
                          "Veuillez accepter la Politique de confidentialité, les Conditions d'utilisation et les Mentions légales.",
                          snackPosition: SnackPosition.TOP,
                          backgroundColor: Colors.red,
                          colorText: Colors.white,
                        );
                        return;
                      }
                      await controller.registerUser(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.color.primaryColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return const CircularProgressIndicator(
                        color: Colors.white,
                      );
                    }
                    return const Text(
                      "Enregistrer",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegalAcceptance() {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: controller.acceptedLegal.value,
            onChanged: (value) {
              controller.acceptedLegal.value = value ?? false;
            },
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text(
              "J'accepte la Politique de confidentialité, les Conditions d'utilisation et les Mentions légales.",
              style: TextStyle(fontSize: 13, height: 1.3),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                InkWell(
                  onTap: () => Get.to(() => PrivacyPolicyPage()),
                  child: Text(
                    "Lire la politique",
                    style: TextStyle(
                      color: AppTheme.color.primaryColor,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => Get.to(() => const TermsOfServicePage()),
                  child: Text(
                    "Lire les CGU",
                    style: TextStyle(
                      color: AppTheme.color.primaryColor,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => Get.to(() => const LegalMentionsPage()),
                  child: Text(
                    "Lire les mentions",
                    style: TextStyle(
                      color: AppTheme.color.primaryColor,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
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
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 8),
          TextFormField(
            controller: controller,
            obscureText: isObscured.value,
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  isObscured.value ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () {
                  isObscured.value = !isObscured.value;
                },
              ),
            ),
          ),
        ],
      );
    });
  }

  // Champ pour sélectionner le type de document
  Widget _buildDocumentTypeSelector() {
    return Obx(() {
      final documentTypes = controller.documentTypes;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Type de document",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 8),
          DropdownButton<DocType>(
            isExpanded: true,
            value: controller.selectedDocType.value,
            hint: Text("Choisissez un type de document"),
            items:
                documentTypes.map((type) {
                  return DropdownMenuItem<DocType>(
                    value: type,
                    child: Text(type.accountDocTypeName),
                  );
                }).toList(),
            onChanged: (value) {
              if (value != null) {
                controller.selectDocumentType(value);
              }
            },
          ),
        ],
      );
    });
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
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ), // Police réduite
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderSelector() {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Sexe",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 8),
          Column(
            children: [
              RadioListTile<String>(
                title: Text("Masculin"),
                value: "Masculin",
                groupValue: controller.selectedGender.value,
                onChanged: (value) {
                  if (value != null) {
                    controller.selectedGender.value = value;
                  }
                },
              ),
              RadioListTile<String>(
                title: Text("Féminin"),
                value: "Féminin",
                groupValue: controller.selectedGender.value,
                onChanged: (value) {
                  if (value != null) {
                    controller.selectedGender.value = value;
                  }
                },
              ),
              RadioListTile<String>(
                title: Text("Autre"),
                value: "Autre",
                groupValue: controller.selectedGender.value,
                onChanged: (value) {
                  if (value != null) {
                    controller.selectedGender.value = value;
                  }
                },
              ),
            ],
          ),
          // Optionnel: Afficher un message d'erreur si le sexe n'est pas sélectionné
          if (controller.selectedGender.value.isEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 16.0, top: 4.0),
              child: Text(
                "Veuillez sélectionner votre sexe.",
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      );
    });
  }

  Widget _buildPhotoPicker({
    required String label,
    required String description,
    required VoidCallback onPick,
    required Rxn<XFile> pickedFile,
    required IconData icon,
    required BuildContext context,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 8),
        Obx(
          () => GestureDetector(
            onTap: onPick,
            child: Container(
              width: MediaQuery.of(context).size.width, // Full width
              height: 150,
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
                          SizedBox(height: 8),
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
                        ),
                      ),
            ),
          ),
        ),
      ],
    );
  }
}
