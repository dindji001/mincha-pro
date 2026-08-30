import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import '../../models/chat/chatMessageModel.dart';
import '../../utils/app_constants.dart';
import '../api/endPoint.dart';

class ChatService {
  static const String baseUrl = Config.apiUrl;

  // Get messages for a visit
  static Future<List<ChatMessage>> getMessages(
    int visitId,
    String token,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl${Endpoints.getChatMessages}/$visitId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['statutcode'] == 1) {
          final List messagesJson = data['messages'] ?? [];
          return messagesJson
              .map((json) => ChatMessage.fromJson(json))
              .toList();
        }
      }
      throw Exception(
        "Erreur serveur (${response.statusCode}): ${response.body}",
      );
    } catch (e) {
      log("Error fetching chat messages: $e");
      rethrow;
    }
  }

  // Send a message
  static Future<Map<String, dynamic>> sendMessage(
    int visitId,
    String message,
    String token,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl${Endpoints.sendChatMessage}'),
        headers: {
          'Authorization': 'Bearer $token',
          'x-access-token': token,
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'visitId': visitId, 'message': message}),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      log("Error sending chat message: $e");
      return {
        'statutcode': 0,
        'message': 'Une erreur est survenue lors de l\'envoi du message.',
      };
    }
  }
}
