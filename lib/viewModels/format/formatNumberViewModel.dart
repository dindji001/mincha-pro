  // Fonction pour formater le prix
  import 'package:get/get.dart';
import 'package:intl/intl.dart';

class FormatNumberViewModel extends GetxController {
  String formatPrice(int price) {
    final formatter = NumberFormat("#,##0", "fr_FR");
    return formatter.format(price).replaceAll(',', ' '); // Remplace la virgule par un espace
  }
  
  // Nouvelle méthode pour formater les devises
  String formatCurrency(dynamic amount) {
    if (amount == null) return "0";
    
    // Convertir en double si ce n'est pas déjà le cas
    double value = amount is int ? amount.toDouble() : amount;
    
    final formatter = NumberFormat("#,##0.00", "fr_FR");
    return formatter.format(value).replaceAll(',', ' '); // Remplace la virgule par un espace
  }
  
  // Méthode générique pour formater un nombre (entier ou décimal)
  String formatNumber(dynamic number) {
    if (number == null) return "0";
    
    if (number is int) {
      return formatPrice(number);
    } else if (number is double) {
      // Si le nombre est un entier déguisé en double (ex: 1000.0), on utilise formatPrice
      if (number == number.toInt()) {
        return formatPrice(number.toInt());
      } else {
        return formatCurrency(number);
      }
    }
    
    // Si le type n'est pas reconnu, on essaie de convertir en double
    try {
      double value = double.parse(number.toString());
      return formatCurrency(value);
    } catch (e) {
      return "0";
    }
  }
}
