import 'package:flutter/material.dart';
import '../../../utils/appTheme.dart';

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FAQ',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.color.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _FaqItem(
              question: 'Comment créer un compte ? ',
              answer:
                  'Allez dans Inscription, choisissez votre type de compte et renseignez vos informations. Vous devrez accepter la politique de confidentialité, les CGU et les mentions légales.',
            ),
            _FaqItem(
              question: 'Pourquoi dois-je ajouter des documents et des photos ? ',
              answer:
                  'Ces éléments servent à vérifier l\'identité et les documents liés aux biens, conformément aux exigences de conformité et de sécurité.',
            ),
            _FaqItem(
              question: 'Je n\'arrive pas à me connecter, que faire ? ',
              answer:
                  'Vérifiez votre email et mot de passe. Si le problème persiste, contactez le support via la page Contact & Support.',
            ),
            _FaqItem(
              question: 'Mon compte est-il activé immédiatement ? ',
              answer:
                  'Après inscription, l\'équipe MINCHA PRO peut analyser et valider votre compte. Le délai peut varier selon le traitement.',
            ),
            _FaqItem(
              question: 'Comment contacter le support ? ',
              answer:
                  'Vous pouvez contacter le support par email, téléphone ou WhatsApp depuis la page Contact & Support dans les Paramètres.',
            ),
          ],
        ),
      ),
    );
  }
}

class _FaqItem extends StatelessWidget {
  final String question;
  final String answer;

  const _FaqItem({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(
          question,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              answer,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Colors.black87,
              ),
            ),
          ),
          Divider(height: 1),
        ],
      ),
    );
  }
}
