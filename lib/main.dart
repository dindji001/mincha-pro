import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:minchapro/services/auth/session/sessionService.dart';
import 'package:minchapro/services/notifications/fcm_token_service.dart';
import 'package:minchapro/views/screens/home/homePage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'utils/appTheme.dart';
import 'services/app_services.dart';
import 'viewModels/annoncement/annoncementViewModel.dart';
import 'viewModels/format/formatNumberViewModel.dart';
import 'viewModels/login/loginViewmModel.dart';
import 'viewModels/propertyImmobilier/propertyImmobilierViewModel.dart';
import 'viewModels/visite/visiteApiViewModel.dart';
import 'views/screens/annonce/announcementDetailPage.dart';
import 'views/screens/annonce/myAnnouncementsPage.dart';
import 'views/screens/auth/authPage.dart';
import 'views/screens/propertyImmobilier/propertyImmobilierPage.dart';
import 'views/screens/setting/parametres.dart'; // Importer la classe SettingsPage
import 'views/screens/splashcreen_page.dart';

const AndroidNotificationChannel _defaultChannel = AndroidNotificationChannel(
  'mincha_default',
  'Notifications',
  description: 'Notifications MINCHA',
  importance: Importance.high,
);

final FlutterLocalNotificationsPlugin _localNotifications =
    FlutterLocalNotificationsPlugin();

Future<void> _ensureLocalNotificationsInitialized() async {
  const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
  const initSettings = InitializationSettings(android: androidSettings);

  await _localNotifications.initialize(
    initSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      if (response.payload != null) {
        final Map<String, dynamic> data = jsonDecode(response.payload!);
        FcmTokenService.instance.handleNotificationClickFromData(data);
      }
    },
  );

  final androidPlugin =
      _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
  await androidPlugin?.createNotificationChannel(_defaultChannel);
}

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  await _ensureLocalNotificationsInitialized();

  try {
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
  } catch (_) {
    // ignore
  }

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialisation des services de l'app (connectivité, cache offline)
  await AppServices.init();

  // Initialisation du service de notifications
  await FcmTokenService.instance.init();

  await initializeDateFormatting(
    'fr_FR',
    null,
  ); // Initialisation de la localisation

  // Initialisation de GetX
  Get.put(FormatNumberViewModel());
  Get.put(AnnouncementViewModel());
  Get.put(PropertyViewModel());
  Get.put(LoginViewModel());
  Get.put(VisiteApiViewModel()); // Ajouter le ViewModel des visites API

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final title = message.notification?.title ?? 'Notification';
      final body = message.notification?.body ?? '';
      if (body.isEmpty && (message.data.isEmpty)) {
        return;
      }

      _localNotifications.show(
        DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title,
        body.isNotEmpty ? body : message.data.toString(),
        NotificationDetails(
          android: AndroidNotificationDetails(
            _defaultChannel.id,
            _defaultChannel.name,
            channelDescription: _defaultChannel.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );

      Get.snackbar(
        title,
        body.isNotEmpty ? body : message.data.toString(),
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 4),
      );
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      final title = message.notification?.title ?? 'Notification';
      final body = message.notification?.body ?? '';

      // Tenter de récupérer l'ID de l'annonce si le type correspond
      final data = message.data;
      final type = data['type']?.toString() ?? '';

      if (type.toLowerCase().contains('announcement') ||
          title.toLowerCase().contains('annonce')) {
        final id = int.tryParse(
          (data['announcementId'] ?? data['announcement_id'] ?? '').toString(),
        );

        if (id != null) {
          SharedPreferences.getInstance().then((prefs) {
            final userToken = prefs.getString('userToken') ?? '';
            Get.to(
              () => AnnouncementDetailPage(
                announcementId: id,
                userToken: userToken,
              ),
            );
          });
          return;
        }
      }

      Get.snackbar(
        title,
        body.isNotEmpty ? body : message.data.toString(),
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 4),
      );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await FcmTokenService.instance.init();
      await SessionService.checkInactivityAndLogoutIfNeeded();
      await SessionService.updateLastActiveNow();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      await SessionService.checkInactivityAndLogoutIfNeeded();
      await SessionService.updateLastActiveNow();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppTheme.color.primaryColor,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppTheme.color.primaryColor,
        ),
        useMaterial3: true,
        fontFamily: "Poppins",
      ),
      initialRoute: '/',
      getPages: [
        GetPage(
          name: '/',
          page:
              () => FutureBuilder<SharedPreferences>(
                future: SharedPreferences.getInstance(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done) {
                    final prefs = snapshot.data;
                    final userToken = prefs?.getString('userToken');
                    final accountToken = prefs?.getString('accountToken');
                    final lastActive =
                        prefs?.getInt('lastActiveAt') ??
                        prefs?.getInt('lastLoginTimestamp');
                    if (userToken != null &&
                        accountToken != null &&
                        lastActive != null) {
                      final last = DateTime.fromMillisecondsSinceEpoch(
                        lastActive,
                      );
                      final inactiveHours =
                          DateTime.now().difference(last).inHours;
                      if (inactiveHours >= SessionService.INACTIVITY_HOURS) {
                        prefs?.remove('userToken');
                        prefs?.remove('accountToken');
                        prefs?.remove('lastActiveAt');
                        prefs?.remove('lastLoginTimestamp');
                        return AuthPage();
                      }
                      return HomePage(
                        userToken: userToken,
                        accountToken: accountToken,
                      );
                    } else {
                      return AuthPage();
                    }
                  }
                  return SplashScreen();
                },
              ),
        ),
        GetPage(name: '/auth', page: () => AuthPage()),
        GetPage(
          name: '/home',
          page:
              () => FutureBuilder<SharedPreferences>(
                future: SharedPreferences.getInstance(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done) {
                    final prefs = snapshot.data;
                    final userToken = prefs?.getString('userToken') ?? '';
                    final accountToken = prefs?.getString('accountToken') ?? '';
                    return HomePage(
                      userToken: userToken,
                      accountToken: accountToken,
                    );
                  }
                  return SplashScreen();
                },
              ),
        ),
        GetPage(
          name: '/properties',
          page:
              () => FutureBuilder<SharedPreferences>(
                future: SharedPreferences.getInstance(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done) {
                    final prefs = snapshot.data;
                    final userToken = prefs?.getString('userToken');
                    final accountToken = prefs?.getString('accountToken');
                    if (userToken == null ||
                        userToken.isEmpty ||
                        accountToken == null ||
                        accountToken.isEmpty) {
                      return AuthPage();
                    }
                    return PropertyPage(userToken: userToken);
                  }
                  return SplashScreen();
                },
              ),
        ),
        GetPage(
          name: '/announcements',
          page:
              () => FutureBuilder<SharedPreferences>(
                future: SharedPreferences.getInstance(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done) {
                    final prefs = snapshot.data;
                    final userToken = prefs?.getString('userToken') ?? '';
                    return MyAnnouncementsPage(userToken: userToken);
                  }
                  return SplashScreen();
                },
              ),
        ),
        GetPage(name: '/settings', page: () => SettingsPage()),
      ],
    );
  }
}
