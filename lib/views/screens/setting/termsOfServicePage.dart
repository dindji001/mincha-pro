import 'package:flutter/material.dart';
import '../../../utils/appTheme.dart';

class TermsOfServicePage extends StatelessWidget {
  const TermsOfServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Conditions d'utilisation",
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
              title: 'CONDITIONS GÉNÉRALES D\'UTILISATION — MINCHA',
              content:
                  '1. Objet\n\nLes présentes CGU ont pour objet de définir les conditions d\'utilisation de la plateforme MINCHA.\n\n'
                  '2. Accès\n\nL\'accès est réservé aux personnes disposant de la capacité juridique.\n\n'
                  '3. Rôle de la plateforme\n\nMINCHA est une plateforme numérique de mise en relation entre :\n\n'
                  '• Clients\n'
                  '• Propriétaires\n'
                  '• Agents immobiliers\n\n'
                  'SIGB agit en qualité d\'intermédiaire technique et n\'est pas partie aux transactions.\n\n'
                  '4. Obligations des utilisateurs\n\nLes utilisateurs s\'engagent à :\n\n'
                  '• Fournir des informations exactes\n'
                  '• Respecter la législation en vigueur\n'
                  '• Ne pas publier de fausses annonces\n'
                  '• Ne pas utiliser la plateforme à des fins frauduleuses\n\n'
                  '5. Vérification des biens\n\nSIGB met en œuvre des procédures de vérification mais ne garantit pas l\'authenticité absolue des informations fournies par les utilisateurs.\n\n'
                  '6. Paiements\n\nLes paiements effectués via la plateforme sont sécurisés mais restent sous la responsabilité des parties contractantes.\n\n'
                  '7. Suspension\n\nSIGB se réserve le droit de suspendre tout compte en cas de non-respect des règles.\n\n'
                  '8. Responsabilité\n\nSIGB ne peut être tenue responsable :\n\n'
                  '• Des litiges entre utilisateurs\n'
                  '• Des pertes financières\n'
                  '• Des fausses informations\n\n'
                  '9. Propriété intellectuelle\n\nTous les contenus de la plateforme sont protégés par le droit de la propriété intellectuelle.\n\n'
                  '10. Droit applicable\n\nLes présentes CGU sont régies par le droit ivoirien et les actes uniformes OHADA.\n\nTribunal compétent : Abidjan.',
            ),
            SizedBox(height: 20),
            _Section(
              title: 'CONDITIONS SPÉCIFIQUES — MINCHA PRO',
              content:
                  'Les professionnels s\'engagent à :\n\n'
                  '• Garantir l\'authenticité des documents\n'
                  '• Respecter la réglementation immobilière\n'
                  '• Autoriser les vérifications\n\n'
                  'SIGB peut retirer toute annonce frauduleuse sans préavis.',
            ),
            SizedBox(height: 20),
            _Section(
              title: 'CLAUSE KYC / AML',
              content:
                  'Afin de prévenir la fraude et le blanchiment, SIGB peut procéder à toute vérification d\'identité et de documents nécessaires.',
            ),
            SizedBox(height: 20),
            _Section(
              title: 'CLAUSE INTERNATIONALE',
              content:
                  'En cas d\'expansion, MINCHA pourra se conformer aux réglementations locales applicables.',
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
