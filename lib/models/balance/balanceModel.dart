class BalanceModel {
  final int balance;
  final int statutcode;

  BalanceModel({
    required this.balance,
    required this.statutcode,
  });

  // Méthode pour créer un objet à partir d'une map (par exemple, d'une API)
  factory BalanceModel.fromJson(Map<String, dynamic> json) {
    return BalanceModel(
      balance: json['balance'] ?? 0,
      statutcode: json['statutcode'] ?? 0,
    );
  }

  // Méthode pour convertir un objet en map (par exemple, pour envoyer à une API)
  Map<String, dynamic> toJson() {
    return {
      'balance': balance,
      'statutcode': statutcode,
    };
  }
}
