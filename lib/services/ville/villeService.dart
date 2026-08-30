import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/ville/villeModale.dart';
import '../../utils/app_constants.dart';
import '../api/endPoint.dart';

class ServiceVille {
  static const String baseUrl = Config.apiUrl;
  static const String endpoint = Endpoints.getAllCity;

  // Récupérer la liste des villes
  static Future<List<Ville>> getAllVille(String token) async {
    final url = Uri.parse("$baseUrl$endpoint");

    try {
      final headers = <String, String>{"Content-Type": "application/json"};

      final t = token.trim();
      if (t.isNotEmpty) {
        headers["Authorization"] = 'Bearer $t';
        headers["x-access-token"] = t;
      }

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        // Vérifier que la clé correcte est utilisée
        if (jsonData['city'] != null) {
          final List<dynamic> villesJson = jsonData['city'];
          return villesJson.map((json) => Ville.fromJson(json)).toList();
        } else {
          throw Exception(
            "Format de réponse invalide, clé 'city' non trouvée.",
          );
        }
      } else {
        print("Erreur: ${response.statusCode}, ${response.body}");
        throw Exception(
          "Impossible de récupérer la liste des villes : ${response.reasonPhrase}",
        );
      }
    } catch (e) {
      print("Erreur réseau : $e");
      throw Exception("Erreur réseau ou serveur inattendue");
    }
  }
}
