import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../utils/app_constants.dart';
import '../api/endPoint.dart';

class PropertyPhoto {
  final int propertyPhotoId;
  final int propertyId;
  final String propertyPhotoName;
  final String createdAt;
  final String updatedAt;

  PropertyPhoto({
    required this.propertyPhotoId,
    required this.propertyId,
    required this.propertyPhotoName,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PropertyPhoto.fromJson(Map<String, dynamic> json) {
    return PropertyPhoto(
      propertyPhotoId: json['propertyPhotoId'] ?? 0,
      propertyId: json['propertyID'] ?? json['propertyId'] ?? 0,
      // Utiliser une chaîne vide si propertyPhotoName est null
      propertyPhotoName: json['propertyPhotoName'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }
}

class PropertyPhotoService {
  static const String baseUrl =
      Config.apiUrl; // Remplacez par l'URL de base de votre API.

  /// Récupérer les photos d'une propriété par son ID
  static Future<List<PropertyPhoto>> getPropertyPhotos(
    int propertyId,
    String userToken,
  ) async {
    final url = Uri.parse(
      '${Config.apiUrl}${Endpoints.getPropertyPhotosEndpoint}/$propertyId',
    );

    try {
      final headers = <String, String>{"Content-Type": "application/json"};

      final token = userToken.trim();
      if (token.isNotEmpty) {
        headers["Authorization"] = 'Bearer $token';
        headers["x-access-token"] = token;
      }

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        print('Photos reçues: ${response.body}'); // Déboguer la réponse
        final data = jsonDecode(response.body);

        // Vérifier si la clé 'propertyPhoto' existe et n'est pas null
        if (data == null ||
            !data.containsKey('propertyPhoto') ||
            data['propertyPhoto'] == null) {
          print("Réponse invalide ou sans photos: $data");
          return [];
        }

        final List<dynamic> propertyPhotosJson = data['propertyPhoto'];

        // Filtrer les entrées null ou invalides
        return propertyPhotosJson
            .where((json) => json != null)
            .map((json) => PropertyPhoto.fromJson(json))
            .toList();
      } else {
        print('Erreur HTTP: ${response.statusCode}, ${response.body}');
        return [];
      }
    } catch (e) {
      print('Erreur lors de la récupération des photos: $e');
      print(StackTrace.current);
      return [];
    }
  }
}
