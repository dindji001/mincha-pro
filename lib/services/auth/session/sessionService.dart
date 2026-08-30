import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../views/screens/auth/authPage.dart';
import '../../../utils/appTheme.dart';
import '../../../viewModels/login/loginViewmModel.dart';

class SessionService {
  static const int INACTIVITY_HOURS = 48;
  static const String lastActiveKey = 'lastActiveAt';
  static const String lastLoginKey = 'lastLoginTimestamp';

  static Future<void> updateLastActiveNow() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(lastActiveKey, DateTime.now().millisecondsSinceEpoch);
  }

  static Future<bool> isInactiveOverThreshold() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ts = prefs.getInt(lastActiveKey) ?? prefs.getInt(lastLoginKey);
      if (ts == null) return true;
      final last = DateTime.fromMillisecondsSinceEpoch(ts);
      final diff = DateTime.now().difference(last);
      return diff.inHours >= INACTIVITY_HOURS;
    } catch (e) {
      return false;
    }
  }

  static Future<void> checkInactivityAndLogoutIfNeeded() async {
    final expired = await isInactiveOverThreshold();
    if (expired) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('userToken');
      await prefs.remove('accountToken');
      await prefs.remove(lastActiveKey);
      await prefs.remove(lastLoginKey);
      if (Get.isRegistered<LoginViewModel>()) {
        final loginVM = Get.find<LoginViewModel>();
        loginVM.clearUserData();
      }
      Get.offAll(() => AuthPage());
      Get.snackbar(
        "Session expirée",
        "Inactivité de plus de 48h. Veuillez vous reconnecter.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.color.primaryColor,
        colorText: Colors.white,
        duration: Duration(seconds: 4),
      );
    }
  }
}
