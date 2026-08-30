import 'package:flutter/material.dart';

class PannesListPage extends StatelessWidget {
  const PannesListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Pannes Signalées")),
      body: ListView(
        children: [
          ListTile(
            title: Text("Panne 1: Problème de plomberie"),
            subtitle: Text("Signalée le 10/12/2024"),
            onTap: () {
              // Action à réaliser en tapant sur une panne signalée
            },
          ),
          ListTile(
            title: Text("Panne 2: Problème électrique"),
            subtitle: Text("Signalée le 09/12/2024"),
            onTap: () {
              // Action à réaliser en tapant sur une panne signalée
            },
          ),
          // Ajouter plus de pannes ici
        ],
      ),
    );
  }
}
