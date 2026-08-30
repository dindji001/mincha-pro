import 'package:get/get.dart';
import 'package:intl/intl.dart'; // Pour formater les dates
import '../../models/pannes/panneModel.dart';

class PanneController extends GetxController {
  // Liste observable des pannes
  var panne = <Panne>[].obs;

  // Charger des pannes fictives
  void loadIssues() {
    panne.assignAll([
      Panne(description: 'Problème de plomberie à la maison 101', timestamp: DateTime.now().subtract(Duration(hours: 1))),
      Panne(description: 'Problème électrique à la maison 102', timestamp: DateTime.now().subtract(Duration(hours: 3))),
      Panne(description: 'Chauffage en panne à la maison 103', timestamp: DateTime.now().subtract(Duration(days: 1))),
      Panne(description: 'Canalisation bouchée à la maison 104', timestamp: DateTime.now().subtract(Duration(days: 2))),
      Panne(description: 'Fuite d\'eau à la maison 105', timestamp: DateTime.now().subtract(Duration(days: 3))),
    ]);
  }

  // Formater la date
  String getFormattedDate(DateTime timestamp) {
    return DateFormat('dd/MM/yyyy - HH:mm').format(timestamp);
  }
}
