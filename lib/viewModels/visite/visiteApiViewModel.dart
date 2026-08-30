import 'package:get/get.dart';
import 'dart:developer';
import '../../models/visite/visiteApiModel.dart';
import '../../services/visite/visiteService.dart';

class VisiteApiViewModel extends GetxController {
  var visits = <VisiteApi>[].obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  // Filtres
  var filteredVisits = <VisiteApi>[].obs;
  var selectedStatus = 'Tous'.obs;
  var searchQuery = ''.obs;

  // Statuts possibles pour les visites
  final List<String> statusOptions = [
    'Tous',
    'En attente',
    'Acceptée',
    'Refusée',
    'Annulée',
  ];

  // Récupérer toutes les visites
  Future<void> fetchOwnerVisits(String accountToken) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final cached = await VisiteService.getCachedVisits();
      if (cached.isNotEmpty) {
        visits.value = cached;
        applyFilter(selectedStatus.value);
      }
      final fetchedVisits = await VisiteService.getOwnerVisits(accountToken);
      visits.value = fetchedVisits;

      // Initialiser les visites filtrées avec toutes les visites
      applyFilter(selectedStatus.value);
    } catch (e) {
      log("Erreur lors de la récupération des visites: $e");
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // Mettre à jour le statut d'une visite
  Future<bool> updateVisitStatus(
    int visitId,
    String newStatus,
    String accountToken,
  ) async {
    try {
      isLoading.value = true;

      final success = await VisiteService.updateVisitStatus(
        visitId,
        newStatus,
        accountToken,
      );

      if (success) {
        // Mettre à jour la visite dans la liste locale
        final index = visits.indexWhere((visit) => visit.visitId == visitId);
        if (index != -1) {
          final updatedVisit = VisiteApi(
            visitId: visits[index].visitId,
            visitDate: visits[index].visitDate,
            visitTime: visits[index].visitTime,
            visitStatus: newStatus,
            visitorName: visits[index].visitorName,
            visitorPhone: visits[index].visitorPhone,
            visitorEmail: visits[index].visitorEmail,
            announcementId: visits[index].announcementId,
            propertyTitle: visits[index].propertyTitle,
            propertyAddress: visits[index].propertyAddress,
            propertyCity: visits[index].propertyCity,
            createdAt: visits[index].createdAt,
            isVisited: visits[index].isVisited,
          );

          visits[index] = updatedVisit;

          // Mettre à jour les visites filtrées
          applyFilter(selectedStatus.value);
        }
      }

      return success;
    } catch (e) {
      log("Erreur lors de la mise à jour du statut de la visite: $e");
      errorMessage.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Appliquer un filtre par statut
  void applyFilter(String status) {
    selectedStatus.value = status;
    final query = searchQuery.value.trim().toLowerCase();
    List<VisiteApi> base = visits.where((v) => v.isVisited != true).toList();
    if (status != 'Tous') {
      base = base.where((v) => v.visitStatus == status).toList();
    }
    if (query.isNotEmpty) {
      base =
          base.where((v) {
            final title = v.propertyTitle.toLowerCase();
            final city = v.propertyCity.toLowerCase();
            final phone = v.visitorPhone.toLowerCase();
            final ann = v.announcementId.toString();
            return title.contains(query) ||
                city.contains(query) ||
                phone.contains(query) ||
                ann.contains(query);
          }).toList();
    }
    base.sort((a, b) {
      final cleanTimeA = a.visitTime.replaceAll('h', ':');
      final cleanTimeB = b.visitTime.replaceAll('h', ':');
      String cleanDateA = a.visitDate.trim();
      if (cleanDateA.contains(' ')) {
        cleanDateA = cleanDateA.split(' ').first;
      } else if (cleanDateA.contains('T')) {
        cleanDateA = cleanDateA.split('T').first;
      }
      String cleanDateB = b.visitDate.trim();
      if (cleanDateB.contains(' ')) {
        cleanDateB = cleanDateB.split(' ').first;
      } else if (cleanDateB.contains('T')) {
        cleanDateB = cleanDateB.split('T').first;
      }
      final da = DateTime.tryParse('$cleanDateA $cleanTimeA') ?? a.createdAt;
      final db = DateTime.tryParse('$cleanDateB $cleanTimeB') ?? b.createdAt;
      return da.compareTo(db);
    });
    filteredVisits.value = base;
  }

  void setSearchQuery(String q) {
    searchQuery.value = q;
    applyFilter(selectedStatus.value);
  }

  void markVisited(int visitId) {
    final index = visits.indexWhere((v) => v.visitId == visitId);
    if (index != -1) {
      final v = visits[index];
      visits[index] = v.copyWith(isVisited: true);
      VisiteService.addVisitedId(visitId);
      VisiteService.saveVisitsToCache(visits);
      applyFilter(selectedStatus.value);
    }
  }

  // Récupérer les prochaines visites (limitées à un certain nombre)
  List<VisiteApi> getUpcomingVisits(int limit) {
    final upcomingVisits =
        visits.where((visit) => visit.isVisited != true).toList();

    // Trier par date (les plus proches en premier)
    upcomingVisits.sort((a, b) {
      try {
        final cleanTimeA = a.visitTime.replaceAll('h', ':');
        final cleanTimeB = b.visitTime.replaceAll('h', ':');
        String cleanDateA = a.visitDate.trim();
        if (cleanDateA.contains(' ')) {
          cleanDateA = cleanDateA.split(' ').first;
        } else if (cleanDateA.contains('T')) {
          cleanDateA = cleanDateA.split('T').first;
        }
        String cleanDateB = b.visitDate.trim();
        if (cleanDateB.contains(' ')) {
          cleanDateB = cleanDateB.split(' ').first;
        } else if (cleanDateB.contains('T')) {
          cleanDateB = cleanDateB.split('T').first;
        }
        final dateA =
            DateTime.tryParse('$cleanDateA $cleanTimeA') ?? a.createdAt;
        final dateB =
            DateTime.tryParse('$cleanDateB $cleanTimeB') ?? b.createdAt;
        return dateA.compareTo(dateB);
      } catch (e) {
        log("Erreur tri getUpcomingVisits: $e");
        return a.createdAt.compareTo(b.createdAt);
      }
    });

    // Limiter le nombre de visites retournées
    if (upcomingVisits.length > limit) {
      return upcomingVisits.sublist(0, limit);
    }

    return upcomingVisits;
  }
}
