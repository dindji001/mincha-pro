import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../utils/appTheme.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  _NotificationSettingsPageState createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  bool _newVisitNotifications = true;
  bool _newMessageNotifications = true;
  bool _paymentNotifications = true;
  bool _announcementNotifications = true;
  bool _maintenanceNotifications = true;

  @override
  void initState() {
    super.initState();
    _loadNotificationSettings();
  }

  Future<void> _loadNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _newVisitNotifications = prefs.getBool('notification_visits') ?? true;
      _newMessageNotifications = prefs.getBool('notification_messages') ?? true;
      _paymentNotifications = prefs.getBool('notification_payments') ?? true;
      _announcementNotifications =
          prefs.getBool('notification_announcements') ?? true;
      _maintenanceNotifications =
          prefs.getBool('notification_maintenance') ?? true;
    });
  }

  Future<void> _saveNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notification_visits', _newVisitNotifications);
    await prefs.setBool('notification_messages', _newMessageNotifications);
    await prefs.setBool('notification_payments', _paymentNotifications);
    await prefs.setBool(
      'notification_announcements',
      _announcementNotifications,
    );
    await prefs.setBool('notification_maintenance', _maintenanceNotifications);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Paramètres de notification',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.color.primaryColor,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          // En-tête
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Gérer vos notifications',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.color.primaryColor,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Activez ou désactivez les notifications pour rester informé des activités importantes.',
                  style: TextStyle(fontSize: 14, color: Colors.black87),
                ),
              ],
            ),
          ),
          SizedBox(height: 20),

          // Notifications de visites
          _buildSwitchTile(
            title: 'Demandes de visite',
            subtitle: 'Notifications pour les nouvelles demandes de visite',
            value: _newVisitNotifications,
            onChanged: (value) {
              setState(() {
                _newVisitNotifications = value;
                _saveNotificationSettings();
              });
            },
            icon: Icons.home,
          ),
          Divider(),

          // Notifications de messages
          _buildSwitchTile(
            title: 'Messages',
            subtitle: 'Notifications pour les nouveaux messages',
            value: _newMessageNotifications,
            onChanged: (value) {
              setState(() {
                _newMessageNotifications = value;
                _saveNotificationSettings();
              });
            },
            icon: Icons.message,
          ),
          Divider(),

          // Notifications de paiements
          _buildSwitchTile(
            title: 'Paiements',
            subtitle: 'Notifications pour les paiements et transactions',
            value: _paymentNotifications,
            onChanged: (value) {
              setState(() {
                _paymentNotifications = value;
                _saveNotificationSettings();
              });
            },
            icon: Icons.payment,
          ),
          Divider(),

          // Notifications d'annonces
          _buildSwitchTile(
            title: 'Annonces',
            subtitle: 'Notifications pour les activités liées aux annonces',
            value: _announcementNotifications,
            onChanged: (value) {
              setState(() {
                _announcementNotifications = value;
                _saveNotificationSettings();
              });
            },
            icon: Icons.announcement,
          ),
          Divider(),

          // Notifications de maintenance
          _buildSwitchTile(
            title: 'Maintenance',
            subtitle: 'Notifications pour les problèmes de maintenance',
            value: _maintenanceNotifications,
            onChanged: (value) {
              setState(() {
                _maintenanceNotifications = value;
                _saveNotificationSettings();
              });
            },
            icon: Icons.build,
          ),

          SizedBox(height: 30),

          // Bouton pour réinitialiser les paramètres
          ElevatedButton(
            onPressed: () {
              _showResetConfirmationDialog();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[200],
              foregroundColor: Colors.black87,
            ),
            child: Text('Réinitialiser les paramètres de notification'),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
    required IconData icon,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      leading: Icon(icon, color: AppTheme.color.primaryColor, size: 28),
      title: Text(
        title,
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppTheme.color.primaryColor,
      ),
    );
  }

  void _showResetConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Réinitialiser les paramètres'),
          content: Text(
            'Voulez-vous vraiment réinitialiser tous les paramètres de notification à leurs valeurs par défaut ?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _newVisitNotifications = true;
                  _newMessageNotifications = true;
                  _paymentNotifications = true;
                  _announcementNotifications = true;
                  _maintenanceNotifications = true;
                  _saveNotificationSettings();
                });
                Navigator.pop(context);
                Get.snackbar(
                  'Paramètres réinitialisés',
                  'Les paramètres de notification ont été réinitialisés',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
              },
              child: Text('Réinitialiser'),
            ),
          ],
        );
      },
    );
  }
}
