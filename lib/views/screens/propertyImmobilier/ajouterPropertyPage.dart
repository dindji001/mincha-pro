import 'package:flutter/material.dart';

class AjouterBienPage extends StatelessWidget {
  const AjouterBienPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Ajouter un Bien")),
      body: Center(child: Text("Formulaire d'ajout de bien ici")),
    );
  }
}
