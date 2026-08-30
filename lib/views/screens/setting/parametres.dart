import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../utils/appTheme.dart';
import '../../../services/notifications/fcm_token_service.dart';
import '../auth/authPage.dart';
import 'aboutPage.dart';
import 'changePasswordPage.dart';
import 'editProfilePage.dart';
import 'notificationSettingsPage.dart';
import 'privacyPolicyPage.dart';
import 'termsOfServicePage.dart';
import 'legalMentionsPage.dart';
import 'faqPage.dart';
import 'contactSupportPage.dart';
import '../notification/notification-page.dart';
import 'accountDeletionRequestPage.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  String _selectedLanguage = 'Français';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _darkModeEnabled = prefs.getBool('dark_mode_enabled') ?? false;
      _selectedLanguage = prefs.getString('selected_language') ?? 'Français';
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', _notificationsEnabled);
    await prefs.setBool('dark_mode_enabled', _darkModeEnabled);
    await prefs.setString('selected_language', _selectedLanguage);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Paramètres',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.color.primaryColor,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0),
        child: ListView(
          children: [
            _buildSectionTitle('Préférences de l\'application'),
            _buildSwitchTile(
              title: 'Notifications',
              subtitle: 'Activer les notifications push',
              value: _notificationsEnabled,
              onChanged: (value) async {
                setState(() {
                  _notificationsEnabled = value;
                });
                await _saveSettings();
                if (value) {
                  await FcmTokenService.instance.syncIfLoggedIn();
                }
              },
              icon: Icons.notifications,
            ),
            Divider(),
            _buildListTile(
              title: 'Mes notifications',
              icon: Icons.notifications,
              onTap: () {
                Get.to(() => const NotificationsPage());
              },
            ),
            Divider(),
            _buildSectionTitle('Gestion du Compte'),
            _buildListTile(
              title: 'Modifier mes informations',
              icon: Icons.account_circle,
              onTap: () {
                Get.to(() => const EditProfilePage());
              },
            ),
            Divider(),
            // Section Confidentialité et Sécurité
            _buildSectionTitle('Confidentialité et Sécurité'),
            _buildListTile(
              title: 'Politique de confidentialité',
              icon: Icons.privacy_tip,
              onTap: () => _viewPrivacyPolicy(context),
            ),
            _buildListTile(
              title: 'Conditions d\'utilisation',
              icon: Icons.description,
              onTap: () => _viewTermsOfService(context),
            ),
            _buildListTile(
              title: 'Mentions légales',
              icon: Icons.gavel,
              onTap: () => _viewLegalMentions(context),
            ),
            _buildListTile(
              title: 'Gestion des données personnelles',
              icon: Icons.security,
              onTap: () => _managePersonalData(context),
            ),
            _buildListTile(
              title: 'Supprimer mon compte',
              subtitle: 'Faire une demande de suppression',
              icon: Icons.delete_forever,
              onTap: () {
                Get.to(() => const AccountDeletionRequestPage());
              },
            ),
            Divider(),

            // Section Support et Aide
            _buildSectionTitle('Support et Aide'),
            _buildListTile(
              title: 'Contacter le support',
              icon: Icons.help_outline,
              onTap: () => _contactSupport(context),
            ),
            _buildListTile(
              title: 'FAQ',
              icon: Icons.question_answer,
              onTap: () => _viewFAQ(context),
            ),
            _buildListTile(
              title: 'À propos de l\'application',
              icon: Icons.info_outline,
              onTap: () => _viewAbout(context),
            ),
            Divider(),

            // Section Déconnexion
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: ElevatedButton(
                onPressed: () => _confirmLogout(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Déconnexion',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Méthode pour construire une section avec un titre
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppTheme.color.primaryColor,
        ),
      ),
    );
  }

  // Méthode pour construire chaque ligne de la liste
  Widget _buildListTile({
    required String title,
    String? subtitle,
    required IconData icon,
    required Function() onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 0),
      leading: Icon(icon, color: AppTheme.color.primaryColor, size: 28),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
      subtitle: subtitle != null ? Text(subtitle) : null,
      onTap: onTap,
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey[600],
      ),
    );
  }

  // Méthode pour construire un switch
  Widget _buildSwitchTile({
    required String title,
    String? subtitle,
    required bool value,
    required Function(bool) onChanged,
    required IconData icon,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 0),
      leading: Icon(icon, color: AppTheme.color.primaryColor, size: 28),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppTheme.color.primaryColor,
      ),
    );
  }

  // Dialogue de sélection de langue
  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Choisir une langue'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLanguageOption('Français'),
              _buildLanguageOption('English'),
              _buildLanguageOption('Español'),
              _buildLanguageOption('العربية'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Annuler'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLanguageOption(String language) {
    return ListTile(
      title: Text(language),
      trailing:
          _selectedLanguage == language
              ? Icon(Icons.check, color: AppTheme.color.primaryColor)
              : null,
      onTap: () {
        setState(() {
          _selectedLanguage = language;
          _saveSettings();
          Navigator.pop(context);
        });
      },
    );
  }

  // Confirmation de déconnexion
  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Déconnexion'),
          content: Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                Get.offAll(() => AuthPage());
              },
              child: Text('Déconnexion', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  // Méthodes pour les actions dans les paramètres
  void _editAccountInfo(BuildContext context) {
    Get.to(() => EditProfilePage());
  }

  void _changePassword(BuildContext context) {
    Get.to(() => ChangePasswordPage());
  }

  void _manageAccountPreferences(BuildContext context) {
    Get.to(() => NotificationSettingsPage());
  }

  void _viewPrivacyPolicy(BuildContext context) {
    Get.to(() => PrivacyPolicyPage());
  }

  void _viewTermsOfService(BuildContext context) {
    Get.to(() => const TermsOfServicePage());
  }

  void _viewLegalMentions(BuildContext context) {
    Get.to(() => const LegalMentionsPage());
  }

  void _managePersonalData(BuildContext context) {
    Get.snackbar('Données personnelles', 'Gérez vos données personnelles...');
  }

  void _contactSupport(BuildContext context) {
    Get.to(() => const ContactSupportPage());
  }

  void _viewFAQ(BuildContext context) {
    Get.to(() => const FaqPage());
  }

  void _viewAbout(BuildContext context) {
    Get.to(() => AboutPage());
  }
}
