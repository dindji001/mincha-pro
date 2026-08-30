import 'package:flutter/material.dart';
import '../../../utils/appTheme.dart';

class LegalMentionsPage extends StatelessWidget {
  const LegalMentionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mentions légales',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.color.primaryColor,
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Section(
              title: 'MENTIONS LÉGALES',
              content:
                  'SIGB informe ses utilisateurs que la plateforme MINCHA fait l\'objet d\'une procédure de déclaration auprès de l\'ARTCI conformément à la réglementation ivoirienne relative aux services numériques et à la protection des données personnelles.',
            ),
            SizedBox(height: 20),
            _Section(
              title: 'STRUCTURE JURIDIQUE DE LA PLATEFORME',
              content:
                  '• SIGB (éditeur et opérateur)\n\n'
                  '• Plateforme MINCHA (Marketplace immobilière)\n\n'
                  '• MINCHA PRO (Interface professionnels)',
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String content;

  const _Section({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.color.primaryColor,
          ),
        ),
        const SizedBox(height: 10),
        const Divider(),
        const SizedBox(height: 10),
        Text(
          content,
          style: const TextStyle(
            fontSize: 15,
            height: 1.5,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}
