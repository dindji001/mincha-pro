import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../../utils/app_constants.dart';
import '../../../utils/user_messages.dart';
import '../../api/endPoint.dart';

class RegisterServices {
  final String baseUrl;

  RegisterServices() : baseUrl = Config.apiUrl;

  Future<Map<String, dynamic>> registerServices({
    required String email,
    required String firstname,
    required String lastname,
    required String phoneNumber,
    required String password,
    required String userType,
    required String gender,
    required String documentType,
    required File selfieFile,
    required File rectoFile,
    required File versoFile,
    String? accountTitle,
    File? logoFile,
    File? documentFile,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl${Endpoints.registerUser}');
      final request = http.MultipartRequest('POST', uri);
      request.headers['Accept'] = 'application/json';
      request.headers['Connection'] = 'close';

      // Vérifier que les fichiers existent et sont valides
      if (!selfieFile.existsSync()) {
        throw Exception("Le fichier selfie n'existe pas: ${selfieFile.path}");
      }
      if (!rectoFile.existsSync()) {
        throw Exception("Le fichier recto n'existe pas: ${rectoFile.path}");
      }
      if (!versoFile.existsSync()) {
        throw Exception("Le fichier verso n'existe pas: ${versoFile.path}");
      }

      // Ajout des fichiers avec des noms de champs corrects
      request.files.add(
        await http.MultipartFile.fromPath('userIdCardFront', rectoFile.path),
      );
      request.files.add(
        await http.MultipartFile.fromPath('userIdCardBack', versoFile.path),
      );
      request.files.add(
        await http.MultipartFile.fromPath('userProfilePhoto', selfieFile.path),
      );

      // Log pour vérifier les fichiers
      print(
        "Fichier selfie: ${selfieFile.path}, taille: ${selfieFile.lengthSync()} bytes",
      );
      print(
        "Fichier recto: ${rectoFile.path}, taille: ${rectoFile.lengthSync()} bytes",
      );
      print(
        "Fichier verso: ${versoFile.path}, taille: ${versoFile.lengthSync()} bytes",
      );

      // Ajout des autres données
      request.fields.addAll({
        'accounTitle': accountTitle ?? '',
        'userFirstname': firstname,
        'userLastname': lastname,
        'userPhoneNumber': phoneNumber,
        'userEmail': email,
        'userPassword': password,
        'accountDocTypeID': documentType,
        'accountTypeID': '4',
        'userTypeID': userType,
        'userGender': gender,
      });

      // Fichiers optionnels si fournis
      if (logoFile != null && logoFile.existsSync()) {
        request.files.add(
          await http.MultipartFile.fromPath('logo_file', logoFile.path),
        );
      }
      if (documentFile != null && documentFile.existsSync()) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'doccument_file',
            documentFile.path,
          ),
        );
      }
      print("Envoi de la requête d'inscription à: $uri");
      print("Données: ${request.fields}");
      print("Fichiers: ${request.files.map((f) => f.field).toList()}");

      final response = await request.send().timeout(
        const Duration(seconds: 30),
      );
      final responseBody = await response.stream.bytesToString();
      print("Réponse du serveur (${response.statusCode}): $responseBody");
      Map<String, dynamic> responseData = {};
      try {
        final decoded = jsonDecode(responseBody);
        if (decoded is Map<String, dynamic>) {
          responseData = decoded;
        } else {
          responseData = {'message': decoded.toString()};
        }
      } catch (_) {
        responseData = {'message': responseBody};
      }

      // Gérer l'erreur spécifique du serveur "checkDuplicatAccount"
      if (responseData['message'] != null &&
          responseData['message'].toString().contains('checkDuplicatAccount')) {
        return {
          'status': 500,
          'success': false,
          'message': 'Problème technique temporaire',
          'userMessage':
              'Le serveur rencontre un problème technique.\nVeuillez réessayer dans quelques minutes ou contactez l\'équipe technique Mincha.',
          'technical': responseData['message'],
        };
      }

      // Gérer tous les cas de succès possibles
      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          responseData['success'] == true ||
          responseData['statutcode'] == 1 ||
          responseData['statutcode'] == "1" ||
          responseData['message'] == "No recipients defined" ||
          (responseData['message'] != null &&
              (responseData['message'].toString().contains("Compte créé avec succès") ||
                  responseData['message'].toString().contains("Bienvenue cher") ||
                  responseData['message'].toString().contains(
                    "Bienvenue chez MINCHA PRO",
                  )))) {
        // Normaliser la réponse pour indiquer un succès
        return {
          'status': 200,
          'success': true,
          'message':
              (responseData['message'] ?? 'Inscription réussie').toString(),
          'userToken': responseData['userToken'],
          'userFirstname': responseData['userFirstname'],
          'userLastname': responseData['userLastname'],
          'userPhoneNumber': responseData['userPhoneNumber'],
          'userEmail': responseData['userEmail'],
          'accounTitle': responseData['accounTitle'],
          'accountNumber': responseData['accountNumber'],
          'accountEmail': responseData['accountEmail'],
        };
      }

      // Gérer d'autres erreurs serveur courantes
      if (responseData['message'] != null) {
        final message = responseData['message'].toString().toLowerCase();

        if (message.contains('email') && message.contains('exist')) {
          return {
            'status': 400,
            'success': false,
            'message': 'Adresse email déjà utilisée',
            'userMessage':
                'Cette adresse email est déjà associée à un compte.\nEssayez de vous connecter ou utilisez une autre adresse.',
          };
        }

        if (message.contains('phone') && message.contains('exist')) {
          return {
            'status': 400,
            'success': false,
            'message': 'Numéro de téléphone déjà utilisé',
            'userMessage':
                'Ce numéro de téléphone est déjà associé à un compte.\nEssayez de vous connecter ou utilisez un autre numéro.',
          };
        }
      }

      // Si nous arrivons ici, c'est que la réponse n'est pas un succès
      return {
        'status': response.statusCode,
        'success': false,
        'message':
            (responseData['message'] ?? 'Erreur d\'inscription').toString(),
        'userMessage': UserMessages.getServerErrorMessage(response.statusCode),
        'data': responseData,
      };
    } catch (e) {
      print("Erreur lors de l'inscription: $e");

      // Gérer les erreurs réseau vs serveur
      final errorMessage = e.toString().toLowerCase();
      if (errorMessage.contains('timeout') ||
          errorMessage.contains('connection')) {
        return {
          'status': 0,
          'success': false,
          'message': 'Problème de connexion',
          'userMessage':
              'Vérifiez votre connexion Internet et réessayez.\nSi le problème persiste, contactez l\'équipe technique Mincha.',
        };
      }

      return {
        'status': 500,
        'success': false,
        'message': 'Erreur technique',
        'userMessage':
            'Une erreur technique s\'est produite.\nContactez l\'équipe technique Mincha pour assistance.',
        'technical': e.toString(),
      };
    }
  }
}
