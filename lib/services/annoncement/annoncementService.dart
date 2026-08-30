import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import '../../models/annoncement/annoncementModal.dart';
import '../../utils/app_constants.dart';
import '../../utils/user_messages.dart';
import '../api/endPoint.dart';
import '../network/network_service.dart';
import '../storage/offline_storage_service.dart';

class AnnouncementService {
  static const String baseUrl = Config.apiUrl;
  static const String endpoint = Endpoints.getAnnoncement;

  static Future<List<Announcement>> getMyAnnouncements(String userToken) async {
    final networkService = NetworkService.instance;
    final storageService = OfflineStorageService.instance;

    // Si pas de connexion, retourner les données en cache
    if (!networkService.isConnected) {
      log("Pas de connexion - Récupération des annonces depuis le cache");
      return await storageService.getCachedAnnouncements(userToken);
    }

    // Utiliser executeWithConnectivity pour gérer la connectivité
    return await networkService.executeWithConnectivity<List<Announcement>>(
          () async {
            final url = Uri.parse("$baseUrl$endpoint");

            final headersList = <Map<String, String>>[
              {
                "Content-Type": "application/json",
                "Accept": "application/json",
                if (userToken.isNotEmpty) "Authorization": 'Bearer $userToken',
              },
              {
                "Content-Type": "application/json",
                "Accept": "application/json",
                if (userToken.isNotEmpty) "x-access-token": userToken,
              },
            ];

            http.Response? response;
            for (final headers in headersList) {
              final r = await http.get(url, headers: headers);
              response = r;
              if (r.statusCode == 200) {
                break;
              }
            }

            if (response == null) {
              throw Exception('Erreur réseau: aucune réponse du serveur');
            }

            log(
              "Réponse du serveur pour getMyAnnouncements: ${response.statusCode}",
            );
            log(
              "CORPS DE LA RÉPONSE (BRUT): ${response.body}",
            ); // LOG AJOUTÉ ICI

            if (response.statusCode == 200) {
              final body = response.body;

              dynamic jsonData;
              try {
                jsonData = jsonDecode(body);
              } catch (e) {
                log('DEBUG: ERROR - JSON decoding failed: $e');
                return [];
              }

              List<Announcement> announcements = [];

              if (jsonData is List) {
                for (var i = 0; i < jsonData.length; i++) {
                  try {
                    if (jsonData[i] is Map<String, dynamic>) {
                      announcements.add(Announcement.fromJson(jsonData[i]));
                    }
                  } catch (e) {
                    log("DEBUG: ERROR parsing list item $i: $e");
                  }
                }
              } else if (jsonData is Map<String, dynamic>) {
                // Tentative de trouver la liste dans les clés connues
                List? rawList;
                if (jsonData['announcement'] is List) {
                  rawList = jsonData['announcement'] as List;
                } else if (jsonData['announcements'] is List) {
                  rawList = jsonData['announcements'] as List;
                } else if (jsonData['data'] is List) {
                  rawList = jsonData['data'] as List;
                } else if (jsonData['payload'] is List) {
                  rawList = jsonData['payload'] as List;
                }

                if (rawList != null) {
                  for (var i = 0; i < rawList.length; i++) {
                    try {
                      if (rawList[i] is Map<String, dynamic>) {
                        announcements.add(Announcement.fromJson(rawList[i]));
                      }
                    } catch (err) {
                      log("DEBUG: ERROR parsing Map item $i: $err");
                    }
                  }
                } else {
                  try {
                    // Parfois l'API renvoie un seul objet si un seul résultat
                    if (jsonData.containsKey('announcementId')) {
                      announcements.add(Announcement.fromJson(jsonData));
                    }
                  } catch (_) {}
                }
              }

              log("DEBUG: TOTAL PARSED ANNOUNCEMENTS: ${announcements.length}");

              if (announcements.isNotEmpty) {
                try {
                  await storageService.cacheAnnouncements(
                    announcements,
                    userToken,
                  );
                } catch (e) {
                  log("DEBUG: Cache warning: $e");
                }
              }
              return announcements;
            } else {
              log(
                "DEBUG: SERVER ERROR ${response.statusCode} - Body: ${response.body}",
              );
              return [];
            }
          },
          fallbackValue: await storageService.getCachedAnnouncements(userToken),
          showError: true,
        ) ??
        [];
  }

  static Future<Announcement?> getAnnouncementById(
    int announcementId,
    String userToken,
  ) async {
    final networkService = NetworkService.instance;
    final storageService = OfflineStorageService.instance;

    // Offline: tenter via le cache
    if (!networkService.isConnected) {
      final cached = await storageService.getCachedAnnouncements(userToken);
      final matches =
          cached.where((a) => a.announcementId == announcementId).toList();
      return matches.isNotEmpty ? matches.first : null;
    }

    // En ligne: essayer plusieurs stratégies avec fallback
    return await networkService.executeWithConnectivity<Announcement?>(
      () async {
        final byIdUrl = Uri.parse("$baseUrl$endpoint/$announcementId");

        // Essayer avec différents headers (Bearer et x-access-token)
        final headersList = <Map<String, String>>[
          {
            "Content-Type": "application/json",
            if (userToken.isNotEmpty) "Authorization": 'Bearer $userToken',
          },
          {
            "Content-Type": "application/json",
            if (userToken.isNotEmpty) "x-access-token": userToken,
          },
        ];

        http.Response? lastResponse;
        for (final headers in headersList) {
          final response = await http.get(byIdUrl, headers: headers);
          lastResponse = response;
          log("GET byId ${response.statusCode} => $byIdUrl");
          if (response.statusCode == 200) {
            final jsonData = jsonDecode(response.body);

            // Formats possibles: {announcement: {...}} ou directement {...}
            Map<String, dynamic>? announcementData;
            if (jsonData is Map<String, dynamic>) {
              if (jsonData.containsKey('announcement') &&
                  jsonData['announcement'] is Map<String, dynamic>) {
                announcementData =
                    jsonData['announcement'] as Map<String, dynamic>;
              } else if (jsonData.containsKey('payload') &&
                  jsonData['payload'] is Map<String, dynamic>) {
                announcementData = jsonData['payload'] as Map<String, dynamic>;
              } else if (jsonData.isNotEmpty) {
                announcementData = jsonData;
              }
            }

            if (announcementData != null) {
              try {
                return Announcement.fromJson(announcementData);
              } catch (e) {
                log("Parsing announcement by id failed: $e");
              }
            }
          }
        }

        // Fallback: récupérer la liste et chercher l'ID
        try {
          final list = await getMyAnnouncements(userToken);
          final matches =
              list.where((a) => a.announcementId == announcementId).toList();
          if (matches.isNotEmpty) return matches.first;
        } catch (e) {
          log("Fallback via liste échoué: $e");
        }

        // Fallback final: cache
        final cached = await storageService.getCachedAnnouncements(userToken);
        final matches =
            cached.where((a) => a.announcementId == announcementId).toList();
        return matches.isNotEmpty ? matches.first : null;
      },
      fallbackValue: null,
      showError: true,
    );
  }

  static Future<bool> deleteAnnouncement(
    int announcementId,
    String token,
  ) async {
    final url = Uri.parse(
      "${Config.apiUrl}${Endpoints.deleteAnnoncement}/$announcementId",
    );
    try {
      final response = await http
          .delete(
            url,
            headers: {
              "Authorization": 'Bearer $token',
              "x-access-token": token,
              "Accept": "application/json",
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['statutcode'] == 1;
      }
      return false;
    } catch (e) {
      log("Erreur suppression annonce: $e");
      return false;
    }
  }

  static Future<bool> updateAnnouncement(
    int announcementId,
    Map<String, dynamic> data,
    String token,
  ) async {
    final url = Uri.parse(
      "${Config.apiUrl}${Endpoints.updateAnnoncement}/$announcementId",
    );
    try {
      final response = await http
          .post(
            url,
            headers: {
              "Authorization": 'Bearer $token',
              "x-access-token": token,
              "Content-Type": "application/json",
              "Accept": "application/json",
            },
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final resData = jsonDecode(response.body);
        return resData['statutcode'] == 1;
      }
      return false;
    } catch (e) {
      log("Erreur mise à jour annonce: $e");
      return false;
    }
  }
}
