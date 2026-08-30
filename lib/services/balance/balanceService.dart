import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../utils/app_constants.dart';
import 'dart:developer';

class ServiceBalance {
  static const String baseUrl = Config.apiUrl;
  static const String endpoint = "api/wallet/get-balance";

  // Récupérer la balance de l'utilisateur
  static Future<Map<String, dynamic>> getBalance(String userToken) async {
    final url = Uri.parse("$baseUrl$endpoint");
    log("GET balance URL: $url");

    try {
      // Essayer avec plusieurs jeux de headers pour maximiser la compatibilité
      final headerCandidates = <Map<String, String>>[
        {
          "x-access-token": userToken,
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        {
          "Authorization": "Bearer $userToken",
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
      ];
      http.Response? lastResponse;
      for (final headers in headerCandidates) {
        final response = await http.get(url, headers: headers);
        lastResponse = response;
        log("get-balance status=${response.statusCode} headers=${headers.keys.join(', ')} body=${response.body}");
        if (response.statusCode == 200) {
          final decoded = jsonDecode(response.body);
          final normalized = _normalizeBalanceResponse(decoded);
          if (normalized != null) return normalized;
          // Si non parsable, retourner brut pour debug
          return {"balance": 0, "statutCode": 200, "message": "Réponse inattendue", "raw": decoded};
        }
        if (![401, 403, 404, 405, 500].contains(response.statusCode)) {
          throw Exception("Impossible de récupérer la balance : ${response.reasonPhrase}");
        }
      }
      if (lastResponse != null) {
        log("Dernier échec get-balance: ${lastResponse.statusCode} ${lastResponse.body}");
        throw Exception("Impossible de récupérer la balance : ${lastResponse.reasonPhrase}");
      }
      throw Exception("Réponse vide du serveur");

    } catch (e) {
      // Gérer les erreurs de connexion ou autres
      log("Erreur réseau get-balance: $e");
      throw Exception("Erreur réseau ou serveur inattendue");
    }
  }

  static Map<String, dynamic>? _normalizeBalanceResponse(dynamic json) {
    if (json is Map<String, dynamic>) {
      int? balance;
      int? statut;
      String? message;
      // Champs simples
      if (json["balance"] is num) balance = (json["balance"] as num).toInt();
      if (json["points"] is num) balance ??= (json["points"] as num).toInt();
      if (json["solde"] is num) balance ??= (json["solde"] as num).toInt();
      if (json["statutCode"] is num) statut = (json["statutCode"] as num).toInt();
      if (json["statusCode"] is num) statut ??= (json["statusCode"] as num).toInt();
      if (json["message"] is String) message = json["message"];
      // Champs imbriqués
      final candidates = ["data", "result", "payload", "wallet"];
      for (final key in candidates) {
        final v = json[key];
        if (v is Map<String, dynamic>) {
          if (v["balance"] is num) balance ??= (v["balance"] as num).toInt();
          if (v["points"] is num) balance ??= (v["points"] as num).toInt();
          if (v["solde"] is num) balance ??= (v["solde"] as num).toInt();
          if (v["statutCode"] is num) statut ??= (v["statutCode"] as num).toInt();
          if (v["statusCode"] is num) statut ??= (v["statusCode"] as num).toInt();
          if (v["message"] is String) message ??= v["message"];
        }
      }
      if (balance != null) {
        return {
          "balance": balance,
          "statutCode": statut ?? 200,
          "message": message ?? "",
        };
      }
      return {
        "balance": 0,
        "statutCode": statut ?? 200,
        "message": message ?? "",
      };
    }
    return null;
  }
}
