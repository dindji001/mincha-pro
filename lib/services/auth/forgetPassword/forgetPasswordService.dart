import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;

import '../../../../utils/app_constants.dart';
import '../../api/endPoint.dart';

class ForgetPasswordService {
  final String baseUrl;
  ForgetPasswordService() : baseUrl = Config.apiUrl;

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    final url = '$baseUrl${Endpoints.forgotPassword}';
    log('Forgot Password URL: $url');

    try {
      final response = await http.post(
        Uri.parse(url),
        body: {'email': email},
        headers: {'Accept': 'application/json'},
      );

      log('Forgot Password Response Status: ${response.statusCode}');
      log('Forgot Password Response Body: ${response.body}');

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': responseData['message']};
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Une erreur est survenue.',
        };
      }
    } catch (e) {
      log('Exception during forgotPassword: $e');
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }

  Future<Map<String, dynamic>> resetPassword(
    String email,
    String otp,
    String password,
  ) async {
    final url = '$baseUrl${Endpoints.resetPassword}';
    log('Reset Password URL: $url');

    try {
      final response = await http.post(
        Uri.parse(url),
        body: {'email': email, 'otp': otp, 'password': password},
        headers: {'Accept': 'application/json'},
      );

      log('Reset Password Response Status: ${response.statusCode}');
      log('Reset Password Response Body: ${response.body}');

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': responseData['message']};
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Une erreur est survenue.',
        };
      }
    } catch (e) {
      log('Exception during resetPassword: $e');
      return {'success': false, 'message': 'Erreur de connexion: $e'};
    }
  }
}
