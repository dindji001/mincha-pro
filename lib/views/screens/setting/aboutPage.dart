import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/appTheme.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'legalMentionsPage.dart';
import 'privacyPolicyPage.dart';
import 'termsOfServicePage.dart';
import 'faqPage.dart';
import 'contactSupportPage.dart';
import '../../../utils/user_messages.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  _AboutPageState createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  String _appVersion = '';
  String _buildNumber = '';

  @override
  void initState() {
    super.initState();
    _getAppInfo();
  }

  Future<void> _getAppInfo() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        _appVersion = packageInfo.version;
        _buildNumber = packageInfo.buildNumber;
      });
    } catch (e) {
      setState(() {
        _appVersion = '1.0.0';
        _buildNumber = '1';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'À propos',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.color.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Logo de l'application
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Center(
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 80,
                  height: 80,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.home_work,
                      size: 60,
                      color: AppTheme.color.primaryColor,
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: 20),

            // Nom de l'application
            Text(
              'MINCHA PRO',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.color.primaryColor,
              ),
            ),
            SizedBox(height: 8),

            // Version de l'application
            Text(
              'Version $_appVersion (Build $_buildNumber)',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            SizedBox(height: 30),

            // Description de l'application
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'MINCHA PRO est une application de gestion immobilière complète qui vous permet de gérer vos propriétés, annonces, visites et paiements en toute simplicité.',
                style: TextStyle(fontSize: 16, height: 1.5),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 30),

            // Informations de contact
            _buildInfoSection(
              title: 'Contact',
              children: [
                _buildContactItem(
                  icon: Icons.email,
                  text: UserMessages.supportEmail,
                  onTap: () => _launchEmail(UserMessages.supportEmail),
                ),
                _buildContactItem(
                  icon: Icons.phone,
                  text: UserMessages.supportPhone,
                  onTap: () => _launchPhone(UserMessages.supportPhone),
                ),
                _buildContactItem(
                  icon: Icons.chat,
                  text: 'WhatsApp: ${UserMessages.supportWhatsApp}',
                  onTap:
                      () => _launchWebsite(
                        'https://wa.me/${UserMessages.supportWhatsApp.replaceAll(RegExp(r"\\D"), "")}',
                      ),
                ),
                _buildContactItem(
                  icon: Icons.language,
                  text: 'www.minchapro.com',
                  onTap: () => _launchWebsite('https://www.minchapro.com'),
                ),
              ],
            ),
            SizedBox(height: 20),

            // Réseaux sociaux
            _buildInfoSection(
              title: 'Suivez-nous',
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildSocialButton(
                      icon: Icons.facebook,
                      onTap:
                          () => _launchWebsite(
                            'https://www.facebook.com/minchapro',
                          ),
                    ),
                    SizedBox(width: 20),
                    _buildSocialButton(
                      icon: Icons.camera_alt,
                      onTap:
                          () => _launchWebsite(
                            'https://www.instagram.com/minchapro',
                          ),
                    ),
                    SizedBox(width: 20),
                    _buildSocialButton(
                      icon: Icons.message,
                      onTap:
                          () => _launchWebsite('https://twitter.com/minchapro'),
                    ),
                    SizedBox(width: 20),
                    _buildSocialButton(
                      icon: Icons.work,
                      onTap:
                          () => _launchWebsite(
                            'https://www.linkedin.com/company/minchapro',
                          ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 30),

            // Informations légales
            _buildInfoSection(
              title: 'Informations légales',
              children: [
                _buildLegalItem(
                  title: 'Conditions d\'utilisation',
                  onTap: () => Get.to(() => const TermsOfServicePage()),
                ),
                _buildLegalItem(
                  title: 'Politique de confidentialité',
                  onTap: () => Get.to(() => PrivacyPolicyPage()),
                ),
                _buildLegalItem(
                  title: 'Mentions légales',
                  onTap: () => Get.to(() => const LegalMentionsPage()),
                ),
                _buildLegalItem(
                  title: 'FAQ',
                  onTap: () => Get.to(() => const FaqPage()),
                ),
                _buildLegalItem(
                  title: 'Contact & Support',
                  onTap: () => Get.to(() => const ContactSupportPage()),
                ),
                _buildLegalItem(
                  title: 'Licences',
                  onTap: () => _showLegalInfo('Licences'),
                ),
              ],
            ),
            SizedBox(height: 30),

            // Copyright
            Text(
              '© 2023 MINCHA PRO. Tous droits réservés.',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.color.primaryColor,
          ),
        ),
        SizedBox(height: 15),
        ...children,
      ],
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppTheme.color.primaryColor, size: 20),
            SizedBox(width: 10),
            Text(text, style: TextStyle(fontSize: 16, color: Colors.black87)),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.color.primaryColor,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildLegalItem({required String title, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            color: Colors.blue[700],
            decoration: TextDecoration.underline,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Future<void> _launchEmail(String email) async {
    final Uri emailUri = Uri(scheme: 'mailto', path: email);

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      Get.snackbar(
        'Erreur',
        'Impossible d\'ouvrir l\'application de messagerie',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _launchPhone(String phone) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phone);

    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      Get.snackbar(
        'Erreur',
        'Impossible d\'ouvrir l\'application téléphonique',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _launchWebsite(String url) async {
    final Uri uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar(
        'Erreur',
        'Impossible d\'ouvrir le navigateur',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _showLegalInfo(String title) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(title),
            content: SingleChildScrollView(
              child: Text(
                'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.',
                style: TextStyle(fontSize: 14),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Fermer'),
              ),
            ],
          ),
    );
  }
}
