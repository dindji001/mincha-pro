import 'package:flutter/material.dart';
import '../../../utils/appTheme.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Politique de confidentialité',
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Politique de confidentialité',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.color.primaryColor,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Dernière mise à jour : 23 février 2026',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
            SizedBox(height: 20),

            _buildSection(
              title: 'POLITIQUE DE CONFIDENTIALITÉ — MINCHAPRO',
              content:
                  'Objet\n\nMINCHAPRO est l\'interface dédiée aux propriétaires et professionnels de l\'immobilier.\n\nLes données collectées visent à :\n\n• Vérifier l\'identité juridique\n• Vérifier les documents des biens\n• Assurer la conformité réglementaire\n• Sécuriser la gestion locative\n\nSIGB agit en qualité d\'intermédiaire technique.',
            ),

            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required String content}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 10),
          Text(
            content,
            style: TextStyle(fontSize: 15, height: 1.5, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
