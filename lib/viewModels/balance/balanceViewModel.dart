import 'package:get/get.dart';
import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/balance/balanceService.dart';
import '../../models/packs/pointPackModel.dart';

class BalanceViewModel extends GetxController {
  // Variables observables
  var balance = 0.obs; // Solde actuel de l'utilisateur
  var statutCode = 0.obs; // Code de statut de l'API
  var isLoading = false.obs; // Indicateur de chargement
  var errorMessage = ''.obs; // Message d'erreur en cas de problème
  var lastMessage = Rxn<String>();

  // Liste des packs
  final List<PointPack> packs = PointPack.getPacks();
  var selectedPack = Rxn<PointPack>();

  @override
  void onInit() {
    super.onInit();
    // Charger la balance au démarrage
    loadBalance();
  }

  // Méthode pour charger les données de balance depuis l'API
  Future<void> loadBalance() async {
    isLoading.value = true;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('userToken');
    if (token != null) {
      try {
        final response = await ServiceBalance.getBalance(token);

        // Mise à jour des valeurs depuis la réponse
        balance.value = response['balance'] ?? 0;
        statutCode.value = response['statutCode'] ?? 0;
        if (response.containsKey('message')) {
          log("Message retour get-balance: ${response['message']}");
          lastMessage.value = response['message'];
        }
        print("Balance utilisateur: ${balance.value} Pts");
        log("Balance utilisateur: ${balance.value} Pts");
      } catch (e) {
        log("Erreur lors du chargement de la balance : $e");
      } finally {
        isLoading.value = false;
      }
    }
  }

  void selectPack(PointPack pack) {
    selectedPack.value = pack;
  }

  // Méthode pour simuler une recharge (peut être étendue pour utiliser une API)
  Future<void> rechargeBalance(int amount) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      // Simuler une recharge locale
      await Future.delayed(Duration(seconds: 2));
      balance.value += amount; // Met à jour le solde localement
      statutCode.value = 1; // Statut de succès simulé
    } catch (e) {
      errorMessage.value = "Erreur lors de la recharge: $e";
      print("Erreur recharge: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
