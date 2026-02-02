class CryptoTransaction {
  final String id;
  final String cryptoId;
  final String cryptoName;
  final String cryptoSymbol;
  final double quantity;
  final double pricePerUnit;
  final DateTime date;
  final String? notes;

  CryptoTransaction({
    required this.id,
    required this.cryptoId,
    required this.cryptoName,
    required this.cryptoSymbol,
    required this.quantity,
    required this.pricePerUnit,
    required this.date,
    this.notes,
  });

  // Convertir en Map pour le stockage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cryptoId': cryptoId,
      'cryptoName': cryptoName,
      'cryptoSymbol': cryptoSymbol,
      'quantity': quantity,
      'pricePerUnit': pricePerUnit,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  // Créer depuis un Map
  factory CryptoTransaction.fromMap(Map<String, dynamic> map) {
    return CryptoTransaction(
      id: map['id'] as String,
      cryptoId: map['cryptoId'] as String,
      cryptoName: map['cryptoName'] as String,
      cryptoSymbol: map['cryptoSymbol'] as String,
      quantity: (map['quantity'] as num).toDouble(),
      pricePerUnit: (map['pricePerUnit'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      notes: map['notes'] as String?,
    );
  }

  // Calculer le coût total de cette transaction
  double get totalCost => quantity * pricePerUnit;
}
