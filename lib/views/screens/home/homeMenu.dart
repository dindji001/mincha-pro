import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:minchapro/utils/appTheme.dart';
import 'package:minchapro/utils/navigation_service.dart';
import 'package:minchapro/views/screens/annonce/myAnnouncementsPage.dart';
import 'package:minchapro/views/screens/paiement/paiementPage.dart';
import 'package:minchapro/views/screens/propertyImmobilier/propertyImmobilierPage.dart';

import 'package:minchapro/utils/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/authPage.dart';
import '../setting/parametres.dart';
import '../setting/editProfilePage.dart';
import '../visites/listesVisites.dart';
import '../visites/visitesApiPage.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildDrawerHeader(context),
          _buildDrawerItem(
            icon: Icons.person,
            text: 'Mon Profil',
            onTap: () {
              Navigator.pop(context);
              Get.to(() => const EditProfilePage());
            },
          ),
          _buildDrawerItem(
            icon: Icons.dashboard,
            text: 'Tableau de bord',
            onTap: () {
              Navigator.pop(context);
            },
          ),
          _buildDrawerItem(
            icon: Icons.home,
            text: 'Mes biens immobiliers',
            onTap: () async {
              Navigator.pop(context);
              final prefs = await SharedPreferences.getInstance();
              final userToken = prefs.getString('userToken') ?? '';
              routeAnimation(context, PropertyPage(userToken: userToken));
            },
          ),

          _buildDrawerItem(
            icon: Icons.announcement,
            text: 'Mes annonces',
            onTap: () async {
              Navigator.pop(context);
              final prefs = await SharedPreferences.getInstance();
              final userToken = prefs.getString('userToken') ?? '';
              if (userToken.isEmpty) {
                Get.snackbar(
                  "Connexion requise",
                  "Connectez-vous pour accéder à vos annonces",
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.orange,
                  colorText: Colors.white,
                );
                Get.to(() => AuthPage());
              } else {
                routeAnimation(
                  context,
                  MyAnnouncementsPage(userToken: userToken),
                );
              }
            },
          ),
          _buildDrawerItem(
            icon: Icons.calendar_today,
            text: 'Visites',
            onTap: () async {
              Navigator.pop(context);
              final prefs = await SharedPreferences.getInstance();
              final accountToken = prefs.getString('accountToken') ?? '';
              if (accountToken.isEmpty) {
                Get.snackbar(
                  "Connexion requise",
                  "Connectez-vous pour accéder aux visites",
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.orange,
                  colorText: Colors.white,
                );
                Get.to(() => AuthPage());
              } else {
                routeAnimation(
                  context,
                  VisitesApiPage(accountToken: accountToken),
                );
              }
            },
          ),
          // _buildDrawerItem(
          //   icon: Icons.warning,
          //   text: 'Pannes signalées',
          //   onTap: () {
          //     // Navigation vers la page des pannes
          //     Navigator.pop(context);
          //   },
          // ),
          // _buildDrawerItem(
          //   icon: Icons.account_balance_wallet,
          //   text: 'Paiements',
          //   onTap: () {
          //     Navigator.pop(context);
          //     routeAnimation(context, PaiementPage());
          //   },
          // ),
          const Divider(),
          _buildDrawerItem(
            icon: Icons.settings,
            text: 'Paramètres',
            onTap: () {
              // Navigation vers la page des paramètres
              Navigator.pop(context);
              Get.to(() => SettingsPage());
            },
          ),
          _buildDrawerItem(
            icon: Icons.logout,
            text: 'Déconnexion',
            onTap: () async {
              Navigator.pop(context);
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              Get.offAll(() => AuthPage());
            },
          ),
        ],
      ),
    );
  }

  // Méthode pour construire l'en-tête du drawer
  Widget _buildDrawerHeader(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        Get.to(() => const EditProfilePage());
      },
      child: DrawerHeader(
        decoration: BoxDecoration(color: AppTheme.color.primaryColor),
        child: FutureBuilder<SharedPreferences>(
          future: SharedPreferences.getInstance(),
          builder: (context, snapshot) {
            final prefs = snapshot.data;
            final firstName = prefs?.getString('userFirstname') ?? '';
            final lastName = prefs?.getString('userLastname') ?? '';
            final profilePhoto = prefs?.getString('userProfilePhoto') ?? '';
            final displayName =
                (firstName.isNotEmpty || lastName.isNotEmpty)
                    ? '$firstName $lastName'
                    : 'MINCHA PRO';
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  backgroundImage:
                      profilePhoto.isNotEmpty
                          ? NetworkImage(
                            profilePhoto.startsWith('http')
                                ? profilePhoto
                                : profilePhoto.startsWith('/')
                                ? Config.apiUrl + profilePhoto
                                : Config.apiUrl +
                                    '/static/accounts/logo/' +
                                    profilePhoto,
                          )
                          : null,
                  child:
                      profilePhoto.isEmpty
                          ? Icon(
                            Icons.person,
                            size: 40,
                            color: AppTheme.color.primaryColor,
                          )
                          : null,
                ),
                SizedBox(height: 10),
                Text(
                  displayName.trim(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Gestion immobilière',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Méthode pour construire un élément du drawer
  Widget _buildDrawerItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.color.primaryColor),
      title: Text(
        text,
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      onTap: onTap,
    );
  }
}
