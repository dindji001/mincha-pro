import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../utils/app_constants.dart';
import '../api/endPoint.dart';

class ServicePropetyLevel {
  static const String baseUrl = Config.apiUrl;

  /// Récupérer les propriétés associées à l'utilisateur
  static Future<List<Map<String, dynamic>>> getAllLevelPropety(String userToken) async {
    final url = Uri.parse("$baseUrl${Endpoints.getpropertyLevel}");

    try {
      final response = await http.get(
        url,
        headers: {
          "Authorization": 'Bearer $userToken', // Ajout du token
          "Content-Type": "application/json",
        },
      );

      // Vérifier si la requête a réussi
      if (response.statusCode == 200) {
        // Décoder le JSON en une liste de Map
        final jsonData = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(jsonData['level']);
      } else {
        // Gérer les erreurs de l'API
        print("Erreur: ${response.statusCode}, ${response.body}");
        throw Exception(
            "Impossible de récupérer les levels de propriété : ${response.reasonPhrase}");
      }
    } catch (e) {
      // Gérer les erreurs de connexion ou autres
      print("Erreur réseau : $e");
      throw Exception("Erreur réseau ou serveur inattendue");
    }
  }
}
