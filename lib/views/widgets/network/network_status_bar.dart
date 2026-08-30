import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/network/network_service.dart';
import '../../../utils/user_messages.dart';

class NetworkStatusBar extends StatelessWidget {
  const NetworkStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NetworkService>(
      builder: (networkService) {
        return Obx(() {
          switch (networkService.networkStatus) {
            case NetworkStatus.offline:
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 16,
                ),
                color: Colors.red.shade600,
                child: Row(
                  children: [
                    const Icon(Icons.wifi_off, color: Colors.white, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        UserMessages.noConnection,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => networkService.checkConnection(),
                      child: Text(
                        UserMessages.retryConnection,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );

            case NetworkStatus.checking:
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 16,
                ),
                color: Colors.orange.shade600,
                child: const Row(
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      UserMessages.checkingConnection,
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              );

            case NetworkStatus.online:
            default:
              return const SizedBox.shrink(); // Ne rien afficher quand tout va bien
          }
        });
      },
    );
  }
}
