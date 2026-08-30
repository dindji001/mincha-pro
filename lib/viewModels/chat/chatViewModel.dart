import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/chat/chatMessageModel.dart';
import '../../services/chat/chatService.dart';

class ChatViewModel extends GetxController {
  final int visitId;
  ChatViewModel({required this.visitId});

  var messages = <ChatMessage>[].obs;
  var isLoading = false.obs;
  var isSending = false.obs;
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  Timer? _refreshTimer;
  String? _token;
  int? _currentUserId;
  String _currentUserType = 'account';

  @override
  void onInit() {
    super.onInit();
    _loadInitialData();
  }

  @override
  void onClose() {
    _refreshTimer?.cancel();
    messageController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  Future<void> _loadInitialData() async {
    final prefs = await SharedPreferences.getInstance();
    _token =
        prefs.getString('accountToken') ??
        prefs.getString('userToken') ??
        prefs.getString('token');

    // Essayer de charger l'ID de plusieurs manières car les clés peuvent varier
    _currentUserId =
        prefs.getInt('accountId') ??
        prefs.getInt('userId') ??
        int.tryParse(prefs.getString('accountId') ?? '') ??
        int.tryParse(prefs.getString('userId') ?? '');

    log(
      "ChatViewModel: Token present: ${_token != null}, UserId: $_currentUserId",
    );

    if (_token != null) {
      fetchMessages();
      // Auto-refresh every 5 seconds
      _refreshTimer = Timer.periodic(
        Duration(seconds: 5),
        (_) => fetchMessages(),
      );
    }
  }

  Future<void> fetchMessages() async {
    if (_token == null) return;

    if (messages.isEmpty) isLoading.value = true;
    try {
      final fetchedMessages = await ChatService.getMessages(visitId, _token!);

      // Si on n'a pas encore l'ID de l'utilisateur actuel, on peut essayer de le déduire
      // si on vient d'envoyer un message ou via le token, mais ici on va juste
      // s'assurer que messages.value est mis à jour.

      bool hadNewMessages = fetchedMessages.length > messages.length;
      messages.value = fetchedMessages;

      if (hadNewMessages) {
        _scrollToBottom();
      }
    } catch (e) {
      log("Error in fetchMessages: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty || _token == null || isSending.value) return;

    isSending.value = true;
    try {
      final result = await ChatService.sendMessage(visitId, text, _token!);

      if (result['statutcode'] == 1) {
        // Optionnel: On pourrait mettre à jour _currentUserId ici si le serveur le renvoyait
        messageController.clear();
        fetchMessages();

        if (result['isFlagged'] == true) {
          Get.snackbar(
            "Attention",
            result['message'] ??
                "Veuillez rester sur la plateforme pour votre sécurité.",
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            duration: Duration(seconds: 5),
          );
        }
      } else {
        Get.snackbar(
          "Erreur",
          result['message'] ?? "Impossible d'envoyer le message",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      isSending.value = false;
    }
  }

  void _scrollToBottom() {
    if (scrollController.hasClients) {
      Future.delayed(Duration(milliseconds: 100), () {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  bool isMe(ChatMessage msg) {
    // Dans l'application Pro, l'utilisateur actuel est toujours de type 'account'.
    // Tout message avec senderType 'account' est donc considéré comme "Moi" (à droite).
    // Tout message avec senderType 'user' est considéré comme "Reçu" (à gauche).
    return msg.senderType == 'account';
  }
}
