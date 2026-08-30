import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import '../../utils/app_constants.dart';
import '../api/endPoint.dart';

class CreateAnnouncementService {
  static const String baseUrl = Config.apiUrl;
  static const String endpoint = 'api/announcement/add-announcement';

  static Future<Map<String, dynamic>> createAnnouncement({
    required String accountToken,
    required int announcementTypeID,
    required double propertyPrice,
    required String propertyDescription,
    required int announcementProperty,
  }) async {
    final url = Uri.parse("$baseUrl$endpoint");

    try {
      log("URL createAnnouncement: $url");
      // Vérifier que le token n'est pas vide
      if (accountToken.isEmpty) {
        throw Exception("Le token d'authentification est vide");
      }

      final Map<String, dynamic> requestBody = {
        "announcementTypeID": announcementTypeID,
        "propertyPrice": propertyPrice,
        "propertyDescription": propertyDescription,
        "announcementProperty": announcementProperty,
      };

      log("Envoi de la requête pour créer une annonce: $requestBody");
      log(
        "Token utilisé (premiers caractères): ${accountToken.length > 10 ? '${accountToken.substring(0, 10)}...' : accountToken}",
      );

      // Créer les en-têtes avec le token
      final headers = {
        "x-access-token": accountToken,
        "Content-Type": "application/json",
      };

      log("En-têtes de la requête: $headers");

      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(requestBody),
      );

      log("Réponse du serveur pour createAnnouncement: ${response.statusCode}");
      log("Corps de la réponse: ${response.body}");

      dynamic jsonData;
      try {
        jsonData = jsonDecode(response.body);
      } catch (e) {
        log("Erreur lors du décodage de la réponse: $e");
      }

      if (response.statusCode == 201 || response.statusCode == 200) {
        return jsonData ?? {};
      } else {
        log("Erreur HTTP: ${response.statusCode}, ${response.body}");
        if (jsonData is Map<String, dynamic> && jsonData['message'] is String) {
          throw Exception(jsonData['message']);
        }
        throw Exception(
          "HTTP ${response.statusCode}: ${response.reasonPhrase}",
        );
      }
    } catch (e) {
      log("Erreur réseau : $e");
      rethrow;
    }
  }
}
