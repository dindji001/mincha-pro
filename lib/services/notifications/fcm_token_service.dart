import 'dart:convert';
import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/app_constants.dart';
import '../../views/screens/chat/chatPage.dart';

class FcmTokenService {
  static final FcmTokenService instance = FcmTokenService._();
  FcmTokenService._();

  static const String notificationsEnabledKey = 'notifications_enabled';
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool(notificationsEnabledKey) ?? true;
      if (!enabled) {
        return;
      }
    } catch (_) {
      // ignore
    }

    try {
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (_) {
      // ignore
    }

    try {
      final status = await Permission.notification.status;
      if (!status.isGranted) {
        await Permission.notification.request();
      }
    } catch (_) {
      // ignore
    }

    // Gestion des notifications reçues en premier plan
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Gestion des clics sur les notifications (app en arrière-plan ou fermée)
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationClick);

    // Vérifier si l'app a été ouverte via une notification (app complètement fermée)
    RemoteMessage? initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationClick(initialMessage);
    }

    try {
      await syncIfLoggedIn();
    } catch (e) {
      log("Erreur initialisation sync FCM: $e");
    }

    FirebaseMessaging.instance.onTokenRefresh.listen((token) async {
      try {
        await syncIfLoggedIn(fcmTokenOverride: token);
      } catch (e) {
        log("Erreur rafraîchissement token FCM: $e");
      }
    });
  }

  void _handleForegroundMessage(RemoteMessage message) {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null && android != null) {
      _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'mincha_default',
            'Notifications',
            channelDescription: 'Notifications MINCHA',
            icon: '@mipmap/ic_launcher',
          ),
        ),
        payload: jsonEncode(message.data),
      );
    }
  }

  void _handleNotificationClick(RemoteMessage message) async {
    handleNotificationClickFromData(message.data);
  }

  void handleNotificationClickFromData(Map<String, dynamic> data) async {
    log('Notification clicked: $data');
    final type = data['type']?.toString();
    final visitIdStr = data['visitId']?.toString();
    final propertyTitle = data['propertyTitle']?.toString() ?? "Discussion";

    if (type == 'chat_message' && visitIdStr != null) {
      final visitId = int.tryParse(visitIdStr);
      if (visitId != null) {
        Get.to(
          () => ChatPage(visitId: visitId, title: propertyTitle),
          transition: Transition.rightToLeft,
        );
      }
    }
  }

  Future<void> syncIfLoggedIn({String? fcmTokenOverride}) async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(notificationsEnabledKey) ?? true;
    if (!enabled) {
      return;
    }

    final accountToken = prefs.getString('accountToken');
    if (accountToken == null || accountToken.isEmpty) {
      return;
    }

    final String? fcmToken;
    try {
      fcmToken =
          fcmTokenOverride ?? await FirebaseMessaging.instance.getToken();
    } catch (e) {
      log("Erreur lors de la récupération du token FCM: $e");
      return;
    }
    if (fcmToken == null || fcmToken.isEmpty) {
      return;
    }

    final cleanBaseUrl =
        Config.apiUrl.endsWith('/')
            ? Config.apiUrl.substring(0, Config.apiUrl.length - 1)
            : Config.apiUrl;
    final url = Uri.parse('$cleanBaseUrl/api/device-token');

    log("FCM: Syncing token to $url");

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'x-access-token': accountToken,
        },
        body: jsonEncode({
          'token': fcmToken,
          'platform': 'android',
          'app': 'minchapro',
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        log("FCM: Token synced successfully");
      } else {
        log(
          "FCM: Failed to sync token. Status: ${response.statusCode}, Body: ${response.body}",
        );
      }
    } catch (e) {
      log("FCM: Error sending token to server: $e");
      return;
    }
  }
}
