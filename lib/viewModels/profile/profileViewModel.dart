import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/auth/profile/profileService.dart';
import '../../utils/appTheme.dart';
import '../../utils/app_constants.dart';

class ProfileViewModel extends GetxController {
  final ProfileService _profileService = ProfileService();
  final ImagePicker _picker = ImagePicker();

  RxString profilePhotoUrl = ''.obs;
  RxBool isLoading = false.obs;

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    profilePhotoUrl.value = prefs.getString('userProfilePhoto') ?? '';
    firstNameController.text = prefs.getString('userFirstname') ?? '';
    lastNameController.text = prefs.getString('userLastname') ?? '';
    emailController.text = prefs.getString('userEmail') ?? '';
    phoneController.text = prefs.getString('userPhoneNumber') ?? '';
  }

  Future<void> updateProfile() async {
    try {
      isLoading.value = true;
      _showLoading();

      final response = await _profileService.updateProfile(
        firstNameController.text,
        lastNameController.text,
        emailController.text,
        phoneController.text,
      );

      Get.back(); // Close loading
      isLoading.value = false;

      if (response['statutcode'] == 1) {
        final user = response['user'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('userFirstname', user['firstname']);
        await prefs.setString('userLastname', user['lastname']);
        await prefs.setString('userEmail', user['email']);
        await prefs.setString('userPhoneNumber', user['phone']);

        Get.snackbar(
          'Succès',
          'Profil mis à jour avec succès',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      if (isLoading.value) Get.back();
      isLoading.value = false;
      Get.snackbar(
        'Erreur',
        e.toString().replaceAll('Exception: ', ''),
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> deleteAccount() async {
    try {
      isLoading.value = true;
      _showLoading();

      final response = await _profileService.deleteAccount();

      Get.back(); // Close loading
      isLoading.value = false;

      if (response['statutcode'] == 1) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();

        Get.offAllNamed('/login'); // Rediriger vers la page de connexion

        Get.snackbar(
          'Compte désactivé',
          response['message'],
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 5),
        );
      }
    } catch (e) {
      if (isLoading.value) Get.back();
      isLoading.value = false;
      Get.snackbar(
        'Erreur',
        e.toString().replaceAll('Exception: ', ''),
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> pickAndUploadProfilePhoto(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);

      if (pickedFile == null) return;

      CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Recadrer la photo',
            toolbarColor: AppTheme.color.primaryColor,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: 'Recadrer la photo',
            aspectRatioLockEnabled: true,
          ),
        ],
      );

      if (croppedFile == null) return;

      isLoading.value = true;
      _showLoading();

      final response = await _profileService.updateProfilePhoto(
        croppedFile.path,
      );

      Get.back(); // Close loading dialog
      isLoading.value = false;

      if (response['statutcode'] == 1) {
        profilePhotoUrl.value = response['photoUrl'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('userProfilePhoto', response['photoUrl']);

        // Notification globale pour mettre à jour l'UI partout
        update();

        Get.snackbar(
          'Succès',
          'Photo de profil mise à jour',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'Erreur',
          response['message'] ?? 'Une erreur est survenue',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      if (isLoading.value) Get.back();
      isLoading.value = false;
      Get.snackbar(
        'Erreur',
        e.toString().replaceAll('Exception: ', ''),
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _showLoading() {
    Get.dialog(
      Center(
        child: CircularProgressIndicator(color: AppTheme.color.primaryColor),
      ),
      barrierDismissible: false,
    );
  }
}
