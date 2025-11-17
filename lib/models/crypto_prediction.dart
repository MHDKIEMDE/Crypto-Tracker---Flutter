class CryptoPrediction {
  final String id;
  final String name;
  final String symbol;
  final double currentPrice;
  final double predictedPrice;
  final double confidence; // 0-100
  final String timeframe; // "Cette semaine", "Ce mois", etc.
  final String reason;
  final DateTime dateAdded;
  final String? algorithmNote;

  CryptoPrediction({
    required this.id,
    required this.name,
    required this.symbol,
    required this.currentPrice,
    required this.predictedPrice,
    required this.confidence,
    required this.timeframe,
    required this.reason,
    required this.dateAdded,
    this.algorithmNote,
  });

  double get potentialGain => ((predictedPrice - currentPrice) / currentPrice) * 100;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'symbol': symbol,
      'currentPrice': currentPrice,
      'predictedPrice': predictedPrice,
      'confidence': confidence,
      'timeframe': timeframe,
      'reason': reason,
      'dateAdded': dateAdded.toIso8601String(),
      'algorithmNote': algorithmNote,
    };
  }

  factory CryptoPrediction.fromJson(Map<String, dynamic> json) {
    return CryptoPrediction(
      id: json['id'],
      name: json['name'],
      symbol: json['symbol'],
      currentPrice: json['currentPrice'].toDouble(),
      predictedPrice: json['predictedPrice'].toDouble(),
      confidence: json['confidence'].toDouble(),
      timeframe: json['timeframe'],
      reason: json['reason'],
      dateAdded: DateTime.parse(json['dateAdded']),
      algorithmNote: json['algorithmNote'],
    );
  }
}

