import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'package:minchapro/views/screens/auth/login/loginPage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/doctypeModel/doctypeModel.dart';
import '../../models/register/users/userType.dart';
import '../../services/auth/register/registerService.dart';
import '../../services/docTypeService/docTypeService.dart';
import '../../utils/appTheme.dart';

class RegisterViewModels extends GetxController {
  // Form keys for validation
  final formKey = GlobalKey<FormState>();
  final passwordFormKey = GlobalKey<FormState>();

  // Document types
  var documentTypes = <DocType>[].obs;
  var selectedDocType = Rx<DocType?>(null);

  // Controllers for form fields
  final nomController = TextEditingController();
  final prenomsController = TextEditingController();
  final telephoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // Observables for image selection
  var selfieImage = Rxn<XFile>();
  var rectoImage = Rxn<XFile>();
  var versoImage = Rxn<XFile>();

  // Observable for current step
  var stepIndex = 0.obs;

  // Observable for loading state
  var isLoading = false.obs;

  // Selected user type and gender
  var selectedUserType = Rx<UserType?>(null);
  var selectedGender = "".obs;

  // Legal acceptance (privacy policy, terms, legal mentions)
  var acceptedLegal = false.obs;

  // User types for selection
  final List<UserType> userTypes = [
    UserType(
      id: 1,
      title: "Agent Immobilier",
      description: "Gérez vos biens et vos clients efficacement.",
      icon: Icons.business,
      color: AppTheme.color.primaryColor,
    ),
    UserType(
      id: 2,
      title: "Bailleur",
      description: "Ajoutez et gérez vos biens locatifs facilement.",
      icon: Icons.home,
      color: AppTheme.color.secondaryColor,
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    loadDocumentTypes();
  }

  Future<void> loadDocumentTypes() async {
    try {
      isLoading.value = true;
      final docTypes = await DocTypeService().getDocTypes();

      final Map<int, DocType> uniqueById = <int, DocType>{};
      for (final t in docTypes) {
        uniqueById.putIfAbsent(t.accountDocTypeId, () => t);
      }
      documentTypes.assignAll(uniqueById.values.toList());

      if (documentTypes.isEmpty) {
        selectedDocType.value = null;
      } else {
        final current = selectedDocType.value;
        if (current == null) {
          selectedDocType.value = documentTypes.first;
        } else {
          final match = documentTypes.where(
            (t) => t.accountDocTypeId == current.accountDocTypeId,
          );
          selectedDocType.value = match.isNotEmpty ? match.first : null;
        }
      }

      print("Types de documents chargés: ${documentTypes.length}");
    } catch (e) {
      print("Erreur lors du chargement des types de documents: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void selectGender(String gender) {
    selectedGender.value = gender;
  }

  void selectDocumentType(DocType docType) {
    // Trouver l'élément exact dans la liste pour éviter les problèmes d'égalité
    final exactDocType = documentTypes.firstWhere(
      (type) => type.accountDocTypeId == docType.accountDocTypeId,
      orElse: () => docType,
    );
    selectedDocType.value = exactDocType;
  }

  // Form validation
  bool validateForm() {
    if (!formKey.currentState!.validate()) {
      Get.snackbar("Erreur", "Veuillez remplir tous les champs obligatoires.");
      return false;
    }
    if (selectedGender.value.isEmpty) {
      Get.snackbar("Erreur", "Veuillez sélectionner votre sexe.");
      return false;
    }
    if (selectedDocType.value == null) {
      Get.snackbar("Erreur", "Veuillez sélectionner un type de document.");
      return false;
    }
    if (rectoImage.value == null || versoImage.value == null) {
      Get.snackbar("Erreur", "Veuillez ajouter toutes les images requises.");
      return false;
    }
    return true;
  }

  // Form validation sans vérification du type de document
  bool validateFormWithoutDocType() {
    if (!formKey.currentState!.validate()) {
      Get.snackbar("Erreur", "Veuillez remplir tous les champs obligatoires.");
      return false;
    }
    if (selectedGender.value.isEmpty) {
      Get.snackbar("Erreur", "Veuillez sélectionner votre sexe.");
      return false;
    }
    if (rectoImage.value == null || versoImage.value == null) {
      Get.snackbar("Erreur", "Veuillez ajouter toutes les images requises.");
      return false;
    }
    return true;
  }

  bool validateStep2() {
    if (selfieImage.value == null) {
      Get.snackbar("Erreur", "Veuillez ajouter une photo selfie.");
      return false;
    }
    return true;
  }

  bool validatePasswordForm() {
    if (!passwordFormKey.currentState!.validate()) {
      Get.snackbar(
        "Erreur",
        "Veuillez remplir correctement les champs de mot de passe.",
      );
      return false;
    }
    return true;
  }

  // Image picking methods
  Future<void> pickImageFromCamera(String label) async {
    try {
      final bool isSelfie = label.toLowerCase() == 'selfie';
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice:
            isSelfie ? CameraDevice.front : CameraDevice.rear,
      );

      if (image == null) return;
      if (image.path.isEmpty) {
        Get.snackbar(
          "Erreur",
          "Impossible de récupérer la photo (chemin vide)",
        );
        return;
      }

      final File file = File(image.path);
      if (!await file.exists()) {
        Get.snackbar(
          "Erreur",
          "La photo n'a pas été enregistrée correctement. Réessayez.",
        );
        return;
      }

      _assignImage(label, image);
      print("Image capturée depuis la caméra pour $label: ${image.path}");

      final int fileSize = await file.length();
      print(
        "Taille du fichier $label: ${(fileSize / 1024).toStringAsFixed(2)} KB",
      );
    } catch (e) {
      print("Erreur camera ($label): $e");
      Get.snackbar(
        "Erreur",
        "Impossible d'ouvrir la caméra. Vérifiez la permission caméra.",
      );
    }
  }

  Future<void> pickImageFromGallery(String label) async {
    try {
      final bool isSelfie = label.toLowerCase() == 'selfie';
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);

      if (image == null) return;
      if (image.path.isEmpty) {
        Get.snackbar("Erreur", "Impossible de récupérer l'image (chemin vide)");
        return;
      }

      final File file = File(image.path);
      if (!await file.exists()) {
        Get.snackbar(
          "Erreur",
          "L'image sélectionnée n'est pas accessible. Réessayez.",
        );
        return;
      }

      _assignImage(label, image);
      print("Image sélectionnée depuis la galerie pour $label: ${image.path}");

      final int fileSize = await file.length();
      print(
        "Taille du fichier $label: ${(fileSize / 1024).toStringAsFixed(2)} KB",
      );
    } catch (e) {
      print("Erreur galerie ($label): $e");
      Get.snackbar("Erreur", "Impossible d'ouvrir la galerie.");
    }
  }

  void _assignImage(String label, XFile image) {
    _cleanupOldPickedFile(label);
    switch (label.toLowerCase()) {
      case 'selfie':
        selfieImage.value = image;
        break;
      case 'recto':
        rectoImage.value = image;
        break;
      case 'verso':
        versoImage.value = image;
        break;
    }
  }

  void _cleanupOldPickedFile(String label) {
    String? oldPath;
    switch (label.toLowerCase()) {
      case 'selfie':
        oldPath = selfieImage.value?.path;
        break;
      case 'recto':
        oldPath = rectoImage.value?.path;
        break;
      case 'verso':
        oldPath = versoImage.value?.path;
        break;
    }

    if (oldPath == null || oldPath.isEmpty) return;
    if (!oldPath.contains('/cache/')) return;

    try {
      final f = File(oldPath);
      if (f.existsSync()) {
        f.deleteSync();
      }
    } catch (_) {
      // ignore
    }
  }

  void showPicker(BuildContext context, String label) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.color.primaryColor,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              if (label.toLowerCase() != 'selfie')
                ListTile(
                  leading: const Icon(Icons.photo_library, color: Colors.white),
                  title: const Text(
                    'Galerie',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    pickImageFromGallery(label);
                    Navigator.of(context).pop();
                  },
                ),
              ListTile(
                leading: const Icon(Icons.photo_camera, color: Colors.white),
                title: const Text(
                  'Camera',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () async {
                  await pickImageFromCamera(label);
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Registration logic
  Future<void> registerUser(BuildContext context) async {
    if (!validatePasswordForm()) return;
    if (!acceptedLegal.value) {
      Get.snackbar(
        "Erreur",
        "Veuillez accepter la Politique de confidentialité, les Conditions d'utilisation et les Mentions légales.",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isLoading.value = true;

      final email = emailController.text.trim();
      final firstname = nomController.text.trim();
      final lastname = prenomsController.text.trim();
      final phoneNumber =
          telephoneController.text.replaceAll(RegExp(r'\\D'), '').trim();
      final password = passwordController.text.trim();
      final userTypeID = selectedUserType.value?.id.toString() ?? '';
      final gender =
          (selectedGender.value == 'Femme' || selectedGender.value == '1')
              ? '1'
              : '0';
      final documentTypeId =
          selectedDocType.value?.accountDocTypeId.toString() ?? '';

      print("Début de l'inscription avec les données:");
      print("Email: $email, Nom: $firstname, Prénom: $lastname");
      print("Téléphone: $phoneNumber, Type utilisateur: $userTypeID");
      print("Genre: $gender, Type document: $documentTypeId");

      // Vérifier que toutes les images sont présentes
      if (selfieImage.value == null) {
        throw Exception("L'image selfie est requise");
      }
      if (rectoImage.value == null) {
        throw Exception("L'image recto est requise");
      }
      if (versoImage.value == null) {
        throw Exception("L'image verso est requise");
      }

      final selfieFile = await _ensureRealFile(
        File(selfieImage.value!.path),
        selfieImage.value!.path,
      );
      final rectoFile = await _ensureRealFile(
        File(rectoImage.value!.path),
        rectoImage.value!.path,
      );
      final versoFile = await _ensureRealFile(
        File(versoImage.value!.path),
        versoImage.value!.path,
      );

      if (!await selfieFile.exists()) {
        throw Exception("Le fichier selfie n'existe pas: ${selfieFile.path}");
      }
      if (!await rectoFile.exists()) {
        throw Exception("Le fichier recto n'existe pas: ${rectoFile.path}");
      }
      if (!await versoFile.exists()) {
        throw Exception("Le fichier verso n'existe pas: ${versoFile.path}");
      }

      // Vérifier les tailles des fichiers
      final selfieSize = await selfieFile.length();
      final rectoSize = await rectoFile.length();
      final versoSize = await versoFile.length();

      print(
        "Taille du fichier selfie: ${(selfieSize / 1024).toStringAsFixed(2)} KB",
      );
      print(
        "Taille du fichier recto: ${(rectoSize / 1024).toStringAsFixed(2)} KB",
      );
      print(
        "Taille du fichier verso: ${(versoSize / 1024).toStringAsFixed(2)} KB",
      );

      final response = await RegisterServices().registerServices(
        email: email,
        firstname: firstname,
        lastname: lastname,
        phoneNumber: phoneNumber,
        password: password,
        userType: userTypeID,
        gender: gender,
        documentType: documentTypeId,
        selfieFile: selfieFile,
        rectoFile: rectoFile,
        versoFile: versoFile,
        accountTitle: '',
        logoFile: null,
        documentFile: null,
      );

      print("Réponse d'inscription: $response");

      String extractBestErrorMessage(Map<String, dynamic> resp) {
        try {
          final data = resp['data'];
          if (data is Map) {
            final nested = data['message']?.toString();
            if (nested != null && nested.trim().isNotEmpty) {
              return nested.trim();
            }
          }
        } catch (_) {}

        final msg = resp['message']?.toString();
        if (msg != null && msg.trim().isNotEmpty) {
          return msg.trim();
        }

        final userMsg = resp['userMessage']?.toString();
        if (userMsg != null && userMsg.trim().isNotEmpty) {
          return userMsg.trim();
        }

        return 'Une erreur est survenue';
      }

      // Vérifier si l'inscription a réussi
      if (response['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('legal_accepted', true);
        await prefs.setInt(
          'legal_accepted_at',
          DateTime.now().millisecondsSinceEpoch,
        );

        // Afficher un snackbar de succès en VERT
        Get.snackbar(
          "Succès",
          extractBestErrorMessage(response),
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );

        _resetForm();

        // Attendre un peu pour que l'utilisateur voit le message vert avant le dialogue
        Future.delayed(const Duration(milliseconds: 500), () {
          showRegistrationSuccessDialog();
        });
      } else {
        final errorMessage = extractBestErrorMessage(response);
        final lower = errorMessage.toLowerCase();

        if ((response['status'] == 400 || response['status'] == 401) &&
            (lower.contains('déjà utilisé') ||
                lower.contains('deja utilise') ||
                lower.contains('déjà utilise'))) {
          Get.snackbar(
            "Erreur",
            errorMessage,
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return;
        }

        Get.snackbar(
          "Erreur",
          errorMessage,
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print("Erreur d'inscription: $e");

      // Vérifier si l'erreur contient un message de succès (cas particulier)
      final errorString = e.toString();
      if (errorString.contains("No recipients defined") ||
          errorString.contains("Bienvenue cher") ||
          errorString.contains("Compte créé avec succès")) {
        _resetForm();
        showRegistrationSuccessDialog();
      } else {
        Get.snackbar(
          "Erreur",
          "Erreur : ${e.toString()}",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<File> _ensureRealFile(File candidate, String sourcePath) async {
    if (await candidate.exists()) return candidate;
    if (sourcePath.startsWith('assets/')) {
      final byteData = await rootBundle.load(sourcePath);
      final dir = await Directory.systemTemp.createTemp('mincha_register_');
      final fileName = sourcePath.split('/').last;
      final out = File(
        '${dir.path}/${DateTime.now().millisecondsSinceEpoch}_$fileName',
      );
      await out.writeAsBytes(byteData.buffer.asUint8List());
      return out;
    }
    return candidate;
  }

  void _resetForm() {
    nomController.clear();
    prenomsController.clear();
    telephoneController.clear();
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    selectedGender.value = "";
    selectedDocType.value = null;
    selfieImage.value = null;
    rectoImage.value = null;
    versoImage.value = null;
    stepIndex.value = 0;
    acceptedLegal.value = false;
  }

  // Nouvelle méthode pour afficher la boîte de dialogue de confirmation
  void showRegistrationSuccessDialog() {
    Get.dialog(
      AlertDialog(
        title: Text(
          "Inscription réussie",
          style: TextStyle(
            color: AppTheme.color.primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 60),
            SizedBox(height: 20),
            Text(
              "Votre demande d'inscription a été enregistrée avec succès.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 10),
            Text(
              "L'équipe MINCHA PRO est en train d'analyser votre compte. Votre compte sera validé dans moins de 24h.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              Get.offAll(() => LoginPageScreen(fromRegistration: true));
            },
            child: Text(
              "OK",
              style: TextStyle(
                color: AppTheme.color.primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      barrierDismissible: false,
    );
  }

  // Définir le type d'utilisateur à partir de la chaîne de caractères
  void setUserTypeFromString(String typeUserString) {
    if (typeUserString == "Agent Immobilier") {
      selectedUserType.value = userTypes.firstWhere(
        (type) => type.title == "Agent Immobilier",
        orElse: () => userTypes.first,
      );
    } else if (typeUserString == "Bailleur") {
      selectedUserType.value = userTypes.firstWhere(
        (type) => type.title == "Bailleur",
        orElse: () => userTypes.last,
      );
    }
    print("Type d'utilisateur défini: ${selectedUserType.value?.title}");
  }
}
