import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/annoncement/annonceType.dart';
import '../../utils/app_constants.dart';
import '../api/endPoint.dart';

class ServiceAnnouncementType {
  static const String baseUrl = Config.apiUrl;
  static const String endpoint = Endpoints.getAnnoncementType;

  static Future<List<AnnouncementType>> getAnnouncementTypes(
    String userToken,
  ) async {
    final url = Uri.parse("$baseUrl$endpoint");

    try {
      final response = await http.get(
        url,
        headers: {
          "Authorization": 'Bearer $userToken', // Ajouter le token ici
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        // Décoder le JSON et mapper la réponse en objets AnnouncementType
        final jsonData = jsonDecode(response.body);
        return (jsonData['announcementType'] as List)
            .map((e) => AnnouncementType.fromJson(e))
            .toList();
      } else {
        print(response.statusCode);
        print("Erreur: ${response.statusCode}, ${response.body}");
        throw Exception(
          "Impossible de récupérer les types d'annonces : ${response.reasonPhrase}",
        );
      }
    } catch (e) {
      print("Erreur réseau : $e");
      throw Exception("Erreur réseau ou serveur inattendue");
    }
  }
}
