import 'package:flutter/material.dart';
import '../widgets/network/network_status_bar.dart';

// EXEMPLE D'UTILISATION DU SYSTÈME DE CONNECTIVITÉ
// Supprimez ce fichier une fois que vous avez intégré le système dans vos vraies pages

class ExampleNetworkPage extends StatelessWidget {
  const ExampleNetworkPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Barre de statut réseau (à ajouter en haut de vos pages importantes)
          const NetworkStatusBar(),
          
          // Contenu principal
          Expanded(
            child: _buildMainContent(context),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi, size: 100, color: Colors.green),
          SizedBox(height: 20),
          Text(
            'Connecté !',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          Text(
            'L\'application fonctionne normalement.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Comment utiliser dans votre main.dart :
/*
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialiser les services
  await AppServices.init();
  
  runApp(MyApp());
}
*/

// Comment utiliser dans une page existante :
/*
class MyExistingPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const NetworkStatusBar(), // Ajoutez cette ligne
          
          Expanded(
            child: YourExistingContent(), // Votre contenu normal
          ),
        ],
      ),
    );
  }
}
*/
