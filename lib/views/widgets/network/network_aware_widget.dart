import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/network/network_service.dart';

class NetworkAwareWidget extends StatelessWidget {
  final Widget child;
  final Widget? offlineWidget;
  final bool showOfflineMessage;
  final VoidCallback? onRetry;

  const NetworkAwareWidget({
    super.key,
    required this.child,
    this.offlineWidget,
    this.showOfflineMessage = true,
    this.onRetry, required FloatingActionButton floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NetworkService>(
      builder: (networkService) {
        return Obx(() {
          if (networkService.networkStatus == NetworkStatus.offline) {
            return offlineWidget ?? _buildOfflineWidget(context, networkService);
          }
          return child;
        });
      },
    );
  }

  Widget _buildOfflineWidget(BuildContext context, NetworkService networkService) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.wifi_off,
                size: 100,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 24),
              Text(
                'Pas de connexion Internet',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Vérifiez votre connexion Wi-Fi ou données mobiles et réessayez.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () async {
                  await networkService.checkConnection();
                  onRetry?.call();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  // Ouvrir les paramètres réseau du téléphone
                  // Vous pouvez utiliser app_settings plugin pour cela
                  Get.snackbar(
                    'Conseil',
                    'Allez dans Paramètres > Wi-Fi pour vérifier votre connexion',
                    icon: const Icon(Icons.settings, color: Colors.white),
                    backgroundColor: Colors.blue.withOpacity(0.8),
                    colorText: Colors.white,
                  );
                },
                child: const Text('Ouvrir les paramètres réseau'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Widget pour afficher un message d'erreur réseau dans une liste
class NetworkErrorWidget extends StatelessWidget {
  final String? message;
  final VoidCallback? onRetry;

  const NetworkErrorWidget({
    super.key,
    this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            message ?? 'Erreur de connexion',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Vérifiez votre connexion Internet',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Réessayer'),
            ),
          ],
        ],
      ),
    );
  }
}

// Widget loading avec gestion réseau
class NetworkAwareLoadingWidget extends StatelessWidget {
  final String? message;

  const NetworkAwareLoadingWidget({
    super.key,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NetworkService>(
      builder: (networkService) {
        return Obx(() {
          if (networkService.networkStatus == NetworkStatus.offline) {
            return NetworkErrorWidget(
              message: 'Connexion requise',
              onRetry: () => networkService.checkConnection(),
            );
          }

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                if (message != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    message!,
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          );
        });
      },
    );
  }
}
