import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/visite/visiteApiModel.dart';
import '../../utils/app_constants.dart';
import '../api/endPoint.dart';
import '../network/network_service.dart';

class VisiteService {
  static const String baseUrl = Config.apiUrl;
  static const String endpoint = "api/announcement/visit/get-owner-visit";
  static const String cacheKey = 'owner_visits_cache';
  static const String visitedIdsKey = 'visited_visit_ids';

  static Future<List<VisiteApi>> getOwnerVisits(String accountToken) async {
    final networkService = NetworkService.instance;
    final prefs = await SharedPreferences.getInstance();

    // Récupérer tous les tokens possibles
    final storedUserToken = prefs.getString('userToken') ?? '';
    final storedAccountToken = prefs.getString('accountToken') ?? '';

    // Créer une liste de tokens uniques à essayer
    final tokensToTry =
        {
          accountToken,
          storedAccountToken,
          storedUserToken,
        }.where((t) => t.isNotEmpty).toList();

    final endpoints = <String>[
      endpoint,
      'api/announcement/visit/getowner-visit',
    ];

    try {
      http.Response? lastResponse;

      for (final token in tokensToTry) {
        final headersList = <Map<String, String>>[
          {
            "Authorization": 'Bearer $token',
            "Content-Type": "application/json",
            "Accept": "application/json",
          },
          {
            "x-access-token": token,
            "Content-Type": "application/json",
            "Accept": "application/json",
          },
        ];

        for (final ep in endpoints) {
          final url = Uri.parse("$baseUrl$ep");
          for (final headers in headersList) {
            log("Essai visites: $url avec token: ${token.substring(0, 8)}...");
            final response = await networkService
                .executeWithConnectivity<http.Response>(() async {
                  return await http.get(url, headers: headers);
                });

            if (response == null) continue;
            lastResponse = response;

            if (response.statusCode == 200) {
              final jsonData = jsonDecode(response.body);
              var list = _parseVisitsJson(jsonData);
              list = await _mergeLocalVisited(list);
              if (list.isNotEmpty) {
                await _saveCache(list);
              }
              return list;
            }
          }
        }
      }

      if (lastResponse != null) {
        log(
          "Échec récupération visites. Dernier code: ${lastResponse.statusCode}, Body: ${lastResponse.body}",
        );
        if (lastResponse.statusCode == 401) {
          throw Exception("Unauthorized");
        }
      }

      final cached = await _loadCache();
      return cached;
    } catch (e) {
      log("Erreur dans getOwnerVisits: $e");
      rethrow;
    }
  }

  static List<VisiteApi> _parseVisitsJson(dynamic jsonData) {
    if (jsonData is List) {
      return jsonData
          .map((e) => VisiteApi.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    if (jsonData is Map<String, dynamic>) {
      final candidateKeys = [
        'visit',
        'visits',
        'data',
        'ownerVisits',
        'ownerVisit',
      ];
      for (final key in candidateKeys) {
        final value = jsonData[key];
        if (value is List) {
          return value
              .map((e) => VisiteApi.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
    }
    return [];
  }

  // Mettre à jour le statut d'une visite
  static Future<bool> updateVisitStatus(
    int visitId,
    String newStatus,
    String accountToken,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${Config.apiUrl}${Endpoints.updateVisitStatus(visitId)}'),
        headers: {
          'Authorization': 'Bearer $accountToken',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'status': newStatus}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['statutcode'] == 1;
      }
      return false;
    } catch (e) {
      log("Erreur lors de la mise à jour du statut: $e");
      return false;
    }
  }

  // Débloquer le contact d'une visite
  static Future<Map<String, dynamic>> unlockContact(
    int visitId,
    String accountToken,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${Config.apiUrl}${Endpoints.unlockContact}'),
        headers: {
          'Authorization': 'Bearer $accountToken',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'visitId': visitId}),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      log("Erreur lors du déblocage du contact: $e");
      return {
        'statutcode': 0,
        'message':
            'Une erreur est survenue lors de la communication avec le serveur.',
      };
    }
  }

  static Future<bool> substractBalance(int visitId, String userToken) async {
    final url = Uri.parse("$baseUrl${Endpoints.walletSubstractBalance}");
    try {
      final response = await http.post(
        url,
        headers: {
          "x-access-token": userToken,
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({"visitId": visitId}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<void> _saveCache(List<VisiteApi> visits) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = visits.map((v) => v.toJson()).toList();
      await prefs.setString(cacheKey, jsonEncode(list));
    } catch (_) {}
  }

  static Future<void> saveVisitsToCache(List<VisiteApi> visits) async {
    await _saveCache(visits);
  }

  static Future<List<VisiteApi>> _loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(cacheKey);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final list =
            decoded
                .map((e) => VisiteApi.fromJson(e as Map<String, dynamic>))
                .toList();
        return await _mergeLocalVisited(list);
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  static Future<List<VisiteApi>> getCachedVisits() async {
    return await _loadCache();
  }

  static Future<Set<int>> _loadVisitedIds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(visitedIdsKey);
    if (raw == null || raw.isEmpty) return <int>{};
    try {
      final list = (jsonDecode(raw) as List).map((e) => e as int).toSet();
      return list;
    } catch (_) {
      return <int>{};
    }
  }

  static Future<void> addVisitedId(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await _loadVisitedIds();
    current.add(id);
    await prefs.setString(visitedIdsKey, jsonEncode(current.toList()));
  }

  static Future<List<VisiteApi>> _mergeLocalVisited(
    List<VisiteApi> list,
  ) async {
    final visited = await _loadVisitedIds();
    if (visited.isEmpty) return list;
    return list
        .map(
          (v) => visited.contains(v.visitId) ? v.copyWith(isVisited: true) : v,
        )
        .toList();
  }
}
