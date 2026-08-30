import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../../utils/app_constants.dart';
import '../api/endPoint.dart';

class ServicePropertyType {
  static const String baseUrl = Config.apiUrl;
  static const String endpoint = Endpoints.getPropertyType;

  // Récupérer les types de propriété
  static Future<List<Map<String, dynamic>>> getPropertyTypes(
    String userToken,
  ) async {
    final url = Uri.parse("$baseUrl$endpoint");
    log("Récupération des types de propriété depuis: $url");

    final headerCandidates = <Map<String, String>>[
      {
        "Authorization": 'Bearer $userToken',
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      {
        "x-access-token": userToken,
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
    ];

    try {
      http.Response? response;

      // Effectuer la requête GET avec plusieurs jeux de headers
      for (final headers in headerCandidates) {
        response = await http.get(url, headers: headers);
        if (response.statusCode != 401) {
          break;
        }
      }

      response ??= await http.get(url, headers: headerCandidates.first);

      log("Réponse du serveur pour getPropertyTypes: ${response.statusCode}");

      // Vérifier si la requête a réussi
      if (response.statusCode == 200) {
        // Décoder le JSON en une liste de Map
        final jsonData = jsonDecode(response.body);
        log("Données reçues: $jsonData");

        if (jsonData['propertyType'] != null) {
          final types = List<Map<String, dynamic>>.from(
            jsonData['propertyType'],
          );
          log("Types extraits: ${types.length}");
          return types;
        } else {
          log("Clé 'propertyType' non trouvée dans la réponse");
          // Vérifier si la structure est différente
          log("Structure de la réponse: ${jsonData.keys.toList()}");
          // Essayer d'autres clés possibles
          if (jsonData['data'] != null &&
              jsonData['data']['propertyType'] != null) {
            final types = List<Map<String, dynamic>>.from(
              jsonData['data']['propertyType'],
            );
            log("Types extraits de data.propertyType: ${types.length}");
            return types;
          }
          return [];
        }
      } else {
        // Gérer les erreurs de l'API
        log("Erreur: ${response.statusCode}, ${response.body}");
        throw Exception(
          "Impossible de récupérer les types de propriété : ${response.reasonPhrase}",
        );
      }
    } catch (e) {
      log("Exception lors de la récupération des types de propriété: $e");
      rethrow;
    }
  }
}
