import 'dart:developer';
import 'package:get/get.dart';
import '../../models/annoncement/annoncementModal.dart';
import '../../services/annoncement/annoncementService.dart';
import '../../services/propertyPhoto/proprietyPhotoById.dart' as photoService;

class MyAnnouncementsViewModel extends GetxController {
  var announcements = <Announcement>[].obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var selectedAnnouncement = Rxn<Announcement>();

  // Récupérer toutes les annonces de l'utilisateur
  Future<void> fetchMyAnnouncements(String userToken) async {
    try {
      log(
        "DEBUG: ViewModel - fetchMyAnnouncements appelé avec token: ${userToken.isNotEmpty ? userToken.substring(0, 10) : 'VIDE'}...",
      );
      isLoading.value = true;
      errorMessage.value = '';

      final fetchedAnnouncements = await AnnouncementService.getMyAnnouncements(
        userToken,
      );

      log(
        "DEBUG: ViewModel - Annonces reçues du service: ${fetchedAnnouncements.length}",
      );

      announcements.assignAll(fetchedAnnouncements);
      update(); // Notifie tous les widgets GetBuilder/GetX
    } catch (e) {
      log("DEBUG: ViewModel - Erreur fatale fetchMyAnnouncements: $e");
      errorMessage.value =
          "Une erreur est survenue lors de la récupération de vos annonces.";
    } finally {
      isLoading.value = false;
    }
  }

  // Récupérer les annonces récentes (limité à un certain nombre)
  Future<void> loadRecentAnnouncements(String userToken) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final fetchedAnnouncements = await AnnouncementService.getMyAnnouncements(
        userToken,
      );

      log(
        "DEBUG: loadRecentAnnouncements - Annonces reçues: ${fetchedAnnouncements.length}",
      );

      if (fetchedAnnouncements.isEmpty) {
        log("DEBUG: loadRecentAnnouncements a reçu 0 annonce.");
      }

      // Trier les annonces par date de création (les plus récentes d'abord)
      fetchedAnnouncements.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      // Limiter à 5 annonces maximum
      final recentAnnouncements =
          fetchedAnnouncements.length > 5
              ? fetchedAnnouncements.sublist(0, 5)
              : fetchedAnnouncements;

      announcements.assignAll(recentAnnouncements);
      update();
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // Récupérer une annonce spécifique par son ID
  Future<void> fetchAnnouncementById(
    int announcementId,
    String userToken,
  ) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final announcement = await AnnouncementService.getAnnouncementById(
        announcementId,
        userToken,
      );
      if (announcement != null) {
        selectedAnnouncement.value = announcement;

        // Récupérer les photos de la propriété associée
        if (userToken.isNotEmpty) {
          final propertyId = announcement.property.propertyId;
          final photos = await photoService
              .PropertyPhotoService.getPropertyPhotos(propertyId, userToken);

          // Mettre à jour les photos de la propriété
          final updatedAnnouncement = selectedAnnouncement.value!;

          // Créer une nouvelle liste de photos pour la propriété
          final propertyPhotos =
              photos
                  .map(
                    (photo) => PropertyPhoto(
                      propertyPhotoId: photo.propertyPhotoId,
                      propertyPhotoName: photo.propertyPhotoName,
                      propertyID:
                          photo
                              .propertyId, // Utiliser propertyId au lieu de propertyID
                    ),
                  )
                  .toList();

          // Mettre à jour l'annonce sélectionnée avec les photos
          updatedAnnouncement.property.propertyPhotos = propertyPhotos;
          selectedAnnouncement.value = updatedAnnouncement;
        }
      } else {
        errorMessage.value = "Annonce non trouvée";
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // Récupérer une annonce avec fallback: liste + photos avec token dédié
  Future<void> fetchAnnouncementByIdWithTokens(
    int announcementId,
    String accountToken,
    String userTokenForPhotos,
  ) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      selectedAnnouncement.value = null; // Réinitialiser avant de charger

      Announcement? announcement;
      try {
        announcement = await AnnouncementService.getAnnouncementById(
          announcementId,
          accountToken,
        );
      } catch (_) {
        announcement = null;
      }

      if (announcement == null) {
        try {
          final list = await AnnouncementService.getMyAnnouncements(
            accountToken,
          );
          announcement = list.firstWhereOrNull(
            (a) => a.announcementId == announcementId,
          );
        } catch (_) {}
      }

      if (announcement != null) {
        selectedAnnouncement.value = announcement;

        // Charger les photos avec le token utilisateur
        if (userTokenForPhotos.isNotEmpty) {
          final propertyId = announcement.property.propertyId;
          final photos = await photoService
              .PropertyPhotoService.getPropertyPhotos(
            propertyId,
            userTokenForPhotos,
          );

          final propertyPhotos =
              photos
                  .map(
                    (photo) => PropertyPhoto(
                      propertyPhotoId: photo.propertyPhotoId,
                      propertyPhotoName: photo.propertyPhotoName,
                      propertyID: photo.propertyId,
                    ),
                  )
                  .toList();

          final updated = selectedAnnouncement.value!;
          updated.property.propertyPhotos = propertyPhotos;
          selectedAnnouncement.value = updated;
        }
      } else {
        errorMessage.value = "Annonce non trouvée";
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // Formater le prix avec des espaces comme séparateurs de milliers
  String formatPrice(double price) {
    return price
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]} ',
        );
  }

  // Obtenir le statut de l'annonce
  String getAnnouncementStatus(int statusId) {
    switch (statusId) {
      case 1:
        return "Active";
      case 2:
        return "En attente";
      case 3:
        return "Vendue/Louée";
      case 4:
        return "Suspendue";
      default:
        return "Inconnu";
    }
  }

  // Obtenir la couleur du statut
  int getStatusColor(int statusId) {
    switch (statusId) {
      case 1:
        return 0xFF4CAF50; // Vert (Active)
      case 2:
        return 0xFFFFA000; // Orange (En attente)
      case 3:
        return 0xFF2196F3; // Bleu (Vendue/Louée)
      case 4:
        return 0xFFE53935; // Rouge (Suspendue)
      default:
        return 0xFF9E9E9E; // Gris
    }
  }

  // Récupérer les annonces récentes (limité à un certain nombre)
  Future<bool> deleteAnnouncement(int announcementId, String token) async {
    try {
      final success = await AnnouncementService.deleteAnnouncement(
        announcementId,
        token,
      );
      if (success) {
        announcements.removeWhere((a) => a.announcementId == announcementId);
      }
      return success;
    } catch (e) {
      log("Erreur ViewModel suppression annonce: $e");
      return false;
    }
  }

  Future<bool> updateAnnouncement(
    int announcementId,
    Map<String, dynamic> data,
    String token,
  ) async {
    try {
      isLoading.value = true;
      final success = await AnnouncementService.updateAnnouncement(
        announcementId,
        data,
        token,
      );
      if (success) {
        await fetchMyAnnouncements(token); // Rafraîchir la liste
      }
      return success;
    } catch (e) {
      log("Erreur ViewModel mise à jour annonce: $e");
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
