import 'dart:async';
import 'dart:developer';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../utils/app_constants.dart';
import '../../utils/user_messages.dart';
import '../ui/error_service.dart';
import '../api/endPoint.dart';

enum NetworkStatus { online, offline, checking }

class NetworkService extends GetxController {
  static NetworkService get instance => Get.find<NetworkService>();

  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  final _networkStatus = NetworkStatus.checking.obs;
  final _isConnected = false.obs;
  int _failedChecks = 0;

  NetworkStatus get networkStatus => _networkStatus.value;
  bool get isConnected => _isConnected.value;

  // Stream pour écouter les changements de statut
  Stream<NetworkStatus> get networkStatusStream => _networkStatus.stream;
  Stream<bool> get isConnectedStream => _isConnected.stream;

  @override
  void onInit() {
    super.onInit();
    _initNetworkMonitoring();
  }

  @override
  void onClose() {
    _connectivitySubscription.cancel();
    super.onClose();
  }

  void _initNetworkMonitoring() {
    // Vérification initiale
    _checkConnectivity();

    // Écouter les changements de connectivité
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) {
      _handleConnectivityChange(results);
    });
  }

  Future<void> _checkConnectivity() async {
    _networkStatus.value = NetworkStatus.checking;

    try {
      final List<ConnectivityResult> connectivityResult =
          await _connectivity.checkConnectivity();
      await _handleConnectivityChange(connectivityResult);
    } catch (e) {
      log('Erreur lors de la vérification de la connectivité: $e');
      _updateNetworkStatus(false);
    }
  }

  Future<void> _handleConnectivityChange(
    List<ConnectivityResult> results,
  ) async {
    if (results.contains(ConnectivityResult.none)) {
      _updateNetworkStatus(false);
      return;
    }

    // Vérifier la connexion réelle avec un ping
    final hasInternet = await _hasInternetConnection();
    _updateNetworkStatus(hasInternet);
  }

  Future<bool> _hasInternetConnection() async {
    try {
      // Ping vers Google et notre serveur
      final List<Future<bool>> pingFutures = [
        _pingServer('https://clients3.google.com/generate_204', timeout: 3),
        _pingServer('${Config.apiUrl}${Endpoints.docType}', timeout: 3),
      ];

      final results = await Future.wait(pingFutures);
      return results.any((result) => result);
    } catch (e) {
      log('Erreur lors du test de connexion: $e');
      return false;
    }
  }

  Future<bool> _pingServer(String url, {int timeout = 10}) async {
    try {
      final response = await http
          .get(Uri.parse(url), headers: {'Accept': 'application/json'})
          .timeout(Duration(seconds: timeout));

      return response.statusCode >= 200 && response.statusCode < 500;
    } catch (e) {
      return false;
    }
  }

  void _updateNetworkStatus(bool isConnected) {
    if (isConnected) {
      _failedChecks = 0;
      _isConnected.value = true;
      _networkStatus.value = NetworkStatus.online;
    } else {
      _failedChecks += 1;
      if (_failedChecks < 2) {
        _isConnected.value = false;
        _networkStatus.value = NetworkStatus.checking;
      } else {
        _isConnected.value = false;
        _networkStatus.value = NetworkStatus.offline;
      }
    }

    log('Statut réseau mis à jour: ${isConnected ? 'En ligne' : 'Hors ligne'}');

    // Afficher une notification à l'utilisateur
    _showNetworkStatusMessage(isConnected);
  }

  void _showNetworkStatusMessage(bool isConnected) {
    // Message de statut réseau désactivé à la demande de l'utilisateur
    /*
    if (!Get.isDialogOpen! && !Get.isSnackbarOpen) {
      if (isConnected) {
        Get.snackbar(
          UserMessages.connectionRestored,
          UserMessages.connectionRestoredDesc,
          backgroundColor: Colors.green.withValues(alpha: 0.9),
          colorText: Colors.white,
          icon: const Icon(Icons.wifi, color: Colors.white),
          duration: const Duration(seconds: 2),
          snackPosition: SnackPosition.TOP,
        );
      } else {
        Get.snackbar(
          UserMessages.noConnection,
          UserMessages.noConnectionDesc,
          backgroundColor: Colors.red.withValues(alpha: 0.9),
          colorText: Colors.white,
          icon: const Icon(Icons.wifi_off, color: Colors.white),
          duration: const Duration(seconds: 5),
          snackPosition: SnackPosition.TOP,
          mainButton: TextButton(
            onPressed: () {
              Get.back();
              checkConnection();
            },
            child: const Text(
              'Réessayer',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }
    }
    */
  }

  // Méthode pour forcer une vérification
  Future<bool> checkConnection() async {
    _networkStatus.value = NetworkStatus.checking;
    final hasConnection = await _hasInternetConnection();
    _updateNetworkStatus(hasConnection);
    return hasConnection;
  }

  // Méthode utilitaire pour les services API
  Future<T?> executeWithConnectivity<T>(
    Future<T> Function() apiCall, {
    T? fallbackValue,
    bool showError = true,
  }) async {
    // Si le statut est en vérification, forcer une vérification avant de conclure
    if (networkStatus == NetworkStatus.checking) {
      await checkConnection();
    }

    if (!isConnected) {
      if (showError) {
        ErrorService.showNetworkError(
          onRetry: () async {
            await checkConnection();
          },
        );
      }
      return fallbackValue;
    }

    try {
      return await apiCall();
    } catch (e) {
      /*
      if (showError) {
        final userMessage = UserMessages.getNetworkErrorMessage(e.toString());
        Get.snackbar(
          'Problème de connexion',
          userMessage,
          backgroundColor: Colors.red.withValues(alpha: 0.9),
          colorText: Colors.white,
          icon: const Icon(Icons.error, color: Colors.white),
          duration: const Duration(seconds: 5),
          mainButton: TextButton(
            onPressed: () {
              Get.back();
              checkConnection();
            },
            child: const Text(
              'Contacter le support',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }
      */
      log('Erreur lors de l\'appel API: $e');
      return fallbackValue;
    }
  }
}
