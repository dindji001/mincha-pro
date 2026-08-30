import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;

import '../../../utils/app_constants.dart';
import '../../api/endPoint.dart';

class LoginService {
  final String baseUrl;
  LoginService() : baseUrl = Config.apiUrl;

  Future<Map<String, dynamic>> login(
    String userPhoneOrEmail,
    String password,
  ) async {
    if (userPhoneOrEmail.isEmpty || password.isEmpty) {
      throw Exception(
        'Les champs email/téléphone et mot de passe sont obligatoires.',
      );
    }

    final url = '$baseUrl${Endpoints.loginUser}';
    log('Login URL: $url');

    // Essayons avec un format de formulaire
    final Map<String, String> formData = {
      'userPhoneOrEmail': userPhoneOrEmail,
      'userPassword': password,
    };

    log('Request Body: $formData');

    try {
      // Envoi des données sous forme de formulaire
      final response = await http.post(
        Uri.parse(url),
        body: formData,
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/json',
        },
      );

      log('Response Status: ${response.statusCode}');
      log('Response Body: ${response.body}');

      // Vérifier si la réponse est vide
      if (response.body.isEmpty) {
        return {'success': false, 'message': 'Réponse vide du serveur'};
      }

      // Décoder la réponse JSON
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      // Si le statut est 200 ou statutcode est 1, considérer comme un succès
      if (response.statusCode == 200 || responseData['statutcode'] == 1) {
        final user = responseData['user'] ?? {};
        return {
          'success': true,
          'userToken': responseData['token'] ?? responseData['userToken'] ?? '',
          'accountToken':
              responseData['token'] ?? responseData['accountToken'] ?? '',
          'userFirstname':
              user['firstname'] ?? responseData['userFirstname'] ?? '',
          'userLastname':
              user['lastname'] ?? responseData['userLastname'] ?? '',
          'userPhoneNumber':
              user['phone'] ?? responseData['userPhoneNumber'] ?? '',
          'userEmail': user['email'] ?? responseData['userEmail'] ?? '',
          'userProfilePhoto':
              user['profilePhoto'] ?? responseData['userProfilePhoto'] ?? '',
          'message': responseData['message'] ?? 'Connexion réussie',
        };
      } else {
        // Si le statut n'est pas 200, c'est une erreur
        final errorMessage =
            responseData['message'] ?? 'Une erreur est survenue.';
        return {'success': false, 'message': errorMessage};
      }
    } catch (e) {
      log('Exception lors de la connexion: $e');
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }
}
