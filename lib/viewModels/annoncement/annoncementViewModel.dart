import 'package:get/get.dart'; // Assure-toi d'importer GetX
import '../../services/annoncement/annoncementType.dart';
import '../../models/annoncement/annonceType.dart';

class AnnouncementViewModel extends GetxController {
  var _announcementTypes = <AnnouncementType>[];
  final _isLoading = false.obs;
  final _errorMessage = Rxn<String>();

  List<AnnouncementType> get announcementTypes => _announcementTypes;
  bool get isLoading => _isLoading.value;
  String? get errorMessage => _errorMessage.value;

  // Fonction pour récupérer les types d'annonces en prenant le token comme paramètre
  Future<void> fetchAnnouncementTypes(String userToken) async {
    _isLoading.value = true;
    _errorMessage.value = null;
    update(); // Met à jour l'état de l'interface

    try {
      _announcementTypes = await ServiceAnnouncementType.getAnnouncementTypes(
        userToken,
      );
    } catch (e) {
      _errorMessage.value =
          "Erreur lors de la récupération des types d'annonces: $e";
    } finally {
      _isLoading.value = false;
      update(); // Met à jour l'état de l'interface
    }
  }
}
