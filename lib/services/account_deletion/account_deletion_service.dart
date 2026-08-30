import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/app_constants.dart';
import '../api/endPoint.dart';
import '../network/network_service.dart';

class AccountDeletionService {
  static const String baseUrl = Config.apiUrl;

  static Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    final accountToken = prefs.getString('accountToken');
    if (accountToken != null && accountToken.isNotEmpty) return accountToken;
    final userToken = prefs.getString('userToken');
    if (userToken != null && userToken.isNotEmpty) return userToken;
    return null;
  }

  static List<Map<String, String>> _headersCandidates(String token) {
    return <Map<String, String>>[
      {
        'x-access-token': token,
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ];
  }

  static Future<Map<String, dynamic>> getStatus() async {
    final token = await _getAuthToken();
    if (token == null) {
      return {
        'success': false,
        'message': 'Vous devez être connecté.',
      };
    }

    final url = Uri.parse('$baseUrl${Endpoints.accountDeletionRequestStatus}');

    final networkService = NetworkService.instance;
    final res = await networkService.executeWithConnectivity(() async {
      for (final headers in _headersCandidates(token)) {
        try {
          final response = await http.get(url, headers: headers);
          if (response.body.isEmpty) {
            continue;
          }
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic>) {
            return {
              'success': response.statusCode >= 200 && response.statusCode < 300,
              'statusCode': response.statusCode,
              ...decoded,
            };
          }
        } catch (e) {
          log('AccountDeletionService.getStatus error: $e');
        }
      }

      return {
        'success': false,
        'message': 'Réponse invalide du serveur',
      };
    }, fallbackValue: <String, dynamic>{'success': false});

    return res ?? {'success': false};
  }

  static Future<Map<String, dynamic>> createRequest({String? reason}) async {
    final token = await _getAuthToken();
    if (token == null) {
      return {
        'success': false,
        'message': 'Vous devez être connecté.',
      };
    }

    final url = Uri.parse('$baseUrl${Endpoints.accountDeletionRequest}');
    final body = jsonEncode({'reason': (reason ?? '').trim()});

    final networkService = NetworkService.instance;
    final res = await networkService.executeWithConnectivity(() async {
      for (final headers in _headersCandidates(token)) {
        try {
          final response = await http.post(url, headers: headers, body: body);
          if (response.body.isEmpty) {
            continue;
          }
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic>) {
            return {
              'success': response.statusCode >= 200 && response.statusCode < 300,
              'statusCode': response.statusCode,
              ...decoded,
            };
          }
        } catch (e) {
          log('AccountDeletionService.createRequest error: $e');
        }
      }

      return {
        'success': false,
        'message': 'Réponse invalide du serveur',
      };
    }, fallbackValue: <String, dynamic>{'success': false});

    return res ?? {'success': false};
  }
}
