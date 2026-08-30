import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../utils/app_constants.dart';
import '../../api/endPoint.dart';

class ProfileService {
  final String baseUrl;
  ProfileService() : baseUrl = Config.apiUrl;

  Future<Map<String, dynamic>> updateProfilePhoto(String imagePath) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl${Endpoints.updateOwnerPhoto}'),
    );

    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });

    request.files.add(await http.MultipartFile.fromPath('photo', imagePath));

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final responseData = jsonDecode(response.body);
      final errorMessage =
          responseData['message'] ??
          'Erreur lors du téléchargement de la photo';
      throw Exception(errorMessage);
    }
  }

  Future<Map<String, dynamic>> updateProfile(
    String firstname,
    String lastname,
    String email,
    String phone,
  ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    final response = await http.post(
      Uri.parse('$baseUrl${Endpoints.updateOwnerProfile}'),
      body: {
        'userFirstname': firstname,
        'userLastname': lastname,
        'userEmail': email,
        'userPhoneNumber': phone,
      },
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final responseData = jsonDecode(response.body);
      final errorMessage =
          responseData['message'] ?? 'Erreur lors de la mise à jour du profil';
      throw Exception(errorMessage);
    }
  }

  Future<Map<String, dynamic>> deleteAccount() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    final response = await http.post(
      Uri.parse('$baseUrl${Endpoints.deleteOwnerAccount}'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final responseData = jsonDecode(response.body);
      final errorMessage =
          responseData['message'] ?? 'Erreur lors de la suppression du compte';
      throw Exception(errorMessage);
    }
  }
}
