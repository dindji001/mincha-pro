import 'package:get/get.dart';
import 'network/network_service.dart';
import 'storage/offline_storage_service.dart';

class AppServices {
  static Future<void> init() async {
    // Initialiser les services dans l'ordre correct
    
    // Service de stockage hors ligne (en premier)
    await Get.putAsync(() async {
      final service = OfflineStorageService();
      await service.onInit();
      return service;
    });
    
    // Service réseau (en second)
    await Get.putAsync(() async {
      final service = NetworkService();
      service.onInit();
      return service;
    });
    
    // Nettoyer le cache expiré au démarrage
    await OfflineStorageService.instance.clearExpiredCache();
  }
}
