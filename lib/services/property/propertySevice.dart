import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import '../../utils/app_constants.dart';
import '../api/endPoint.dart';

class ServiceProperty {
  static const String baseUrl = Config.apiUrl;

  static Future<List<Map<String, dynamic>>> getMyProperties(
    String userToken,
  ) async {
    final url = Uri.parse('${Config.apiUrl}${Endpoints.getMyProperty}');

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
      for (final headers in headerCandidates) {
        response = await http
            .get(url, headers: headers)
            .timeout(const Duration(seconds: 30));
        if (response.statusCode != 401) {
          break;
        }
      }

      response ??= await http
          .get(url, headers: headerCandidates.first)
          .timeout(const Duration(seconds: 30));

      print("Réponse du serveur pour getMyProperties: ${response.statusCode}");
      print("Corps de la réponse: ${response.body}");

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        if (jsonData is Map<String, dynamic> &&
            jsonData.containsKey('property')) {
          final List<dynamic> propertiesList = jsonData['property'];

          return propertiesList
              .where((e) => e != null)
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }

        log("Format de réponse inattendu : ${response.body}");
        return [];
      } else {
        log("Erreur HTTP: ${response.statusCode}, ${response.body}");
        throw Exception(
          "Erreur de récupération des propriétés : ${response.reasonPhrase}",
        );
      }
    } catch (e) {
      log("Erreur réseau : $e");
      print(StackTrace.current);
      throw Exception("Erreur réseau ou serveur inattendue: $e");
    }
  }

  static Future<bool> deleteProperty(int propertyId, String token) async {
    final url = Uri.parse(
      '${Config.apiUrl}${Endpoints.deleteProperty}/$propertyId',
    );
    try {
      final response = await http
          .delete(
            url,
            headers: {
              "Authorization": 'Bearer $token',
              "x-access-token": token,
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['statutcode'] == 1;
      }
      return false;
    } catch (e) {
      log("Erreur suppression propriété: $e");
      return false;
    }
  }

  static Future<bool> updateProperty(
    int propertyId,
    Map<String, dynamic> data,
    String token,
  ) async {
    final url = Uri.parse(
      '${Config.apiUrl}${Endpoints.updateProperty}/$propertyId',
    );
    try {
      final response = await http
          .post(
            url,
            headers: {
              "Authorization": 'Bearer $token',
              "x-access-token": token,
              "Content-Type": "application/json",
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
      log("Erreur mise à jour propriété: $e");
      return false;
    }
  }
}
