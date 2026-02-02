import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/crypto_prediction.dart';

/// Service pour générer des prédictions basées sur l'analyse technique
class PredictionAlgorithmService {
  /// Génère des prédictions pour une liste de cryptomonnaies
  static Future<List<CryptoPrediction>> generatePredictions(
    List<String> cryptoIds,
  ) async {
    List<CryptoPrediction> predictions = [];

    for (String cryptoId in cryptoIds) {
      try {
        final prediction = await _analyzeCrypto(cryptoId);
        if (prediction != null) {
          predictions.add(prediction);
        }
      } catch (e) {
        // Ignorer les erreurs pour une crypto et continuer
        continue;
      }
    }

    // Trier par score de confiance décroissant
    predictions.sort((a, b) => b.confidence.compareTo(a.confidence));

    return predictions;
  }

  /// Analyse une cryptomonnaie et génère une prédiction
  static Future<CryptoPrediction?> _analyzeCrypto(String cryptoId) async {
    try {
      // Récupérer les données de marché
      final marketResponse = await http.get(
        Uri.parse(
          'https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&ids=$cryptoId&sparkline=false',
        ),
      ).timeout(const Duration(seconds: 10));

      if (marketResponse.statusCode != 200) return null;

      final marketData = json.decode(marketResponse.body);
      if (marketData.isEmpty) return null;

      final data = marketData[0];

      // Récupérer l'historique des prix (7 jours)
      final historyResponse = await http.get(
        Uri.parse(
          'https://api.coingecko.com/api/v3/coins/$cryptoId/market_chart?vs_currency=usd&days=7',
        ),
      ).timeout(const Duration(seconds: 10));

      if (historyResponse.statusCode != 200) return null;

      final historyData = json.decode(historyResponse.body);
      final prices = (historyData['prices'] as List)
          .map((p) => (p[1] as num).toDouble())
          .toList();

      if (prices.length < 2) return null;

      // Calculer les indicateurs
      final currentPrice = (data['current_price'] as num).toDouble();
      final priceChange24h = (data['price_change_percentage_24h'] ?? 0.0).toDouble();
      final volume24h = (data['total_volume'] ?? 0.0).toDouble();
      final marketCap = (data['market_cap'] ?? 0.0).toDouble();
      
      // Calculer le momentum
      final momentum7d = prices.isNotEmpty
          ? ((currentPrice - prices.first) / prices.first) * 100
          : 0.0;

      // Calculer le volume relatif (simplifié)
      final avgVolume = prices.length > 1
          ? volume24h / prices.length
          : volume24h;
      final volumeRatio = avgVolume > 0 ? volume24h / avgVolume : 1.0;

      // Calculer le RSI simplifié
      final rsi = _calculateSimpleRSI(prices);

      // Trouver support et résistance
      final support = prices.reduce((a, b) => a < b ? a : b);
      final resistance = prices.reduce((a, b) => a > b ? a : b);
      final supportDistance = ((currentPrice - support) / support) * 100;
      final resistanceDistance = ((resistance - currentPrice) / currentPrice) * 100;

      // Calculer le score de prédiction
      double score = 0.0;

      // Momentum (30%)
      score += (priceChange24h + momentum7d) / 2 * 0.3;

      // Volume (20%)
      if (volumeRatio > 1.5) score += 20;
      if (volumeRatio < 0.7) score -= 20;

      // Position support/résistance (25%)
      if (supportDistance < 5) score += 25; // Proche du support
      if (resistanceDistance < 5) score -= 25; // Proche de la résistance

      // RSI (15%)
      if (rsi < 30) score += 15; // Sursous-achat
      if (rsi > 70) score -= 15; // Survente

      // Tendance (10%)
      if (priceChange24h > 0 && momentum7d > 0) score += 10;
      if (priceChange24h < 0 && momentum7d < 0) score -= 10;

      score = score.clamp(-100.0, 100.0);

      // Générer la prédiction
      final confidence = score.abs();
      if (confidence < 30) return null; // Ignorer les signaux faibles

      final predictedChange = score / 10; // Convertir en %
      final predictedPrice = currentPrice * (1 + predictedChange / 100);

      final reason = _generateReason(
        priceChange24h,
        volumeRatio,
        rsi,
        supportDistance,
        resistanceDistance,
      );

      return CryptoPrediction(
        id: cryptoId,
        name: data['name'] ?? 'Unknown',
        symbol: (data['symbol'] ?? '???').toUpperCase(),
        currentPrice: currentPrice,
        predictedPrice: predictedPrice,
        confidence: confidence,
        timeframe: 'Cette semaine',
        reason: reason,
        dateAdded: DateTime.now(),
        algorithmNote: 'Score: ${score.toStringAsFixed(1)} | RSI: ${rsi.toStringAsFixed(1)} | Volume ratio: ${volumeRatio.toStringAsFixed(2)}',
      );
    } catch (e) {
      return null;
    }
  }

  /// Calcule un RSI simplifié
  static double _calculateSimpleRSI(List<double> prices) {
    if (prices.length < 14) return 50.0; // RSI neutre si pas assez de données

    List<double> changes = [];
    for (int i = 1; i < prices.length; i++) {
      changes.add(prices[i] - prices[i - 1]);
    }

    final gains = changes.where((c) => c > 0).toList();
    final losses = changes.where((c) => c < 0).map((c) => -c).toList();

    if (gains.isEmpty && losses.isEmpty) return 50.0;

    final avgGain = gains.isEmpty ? 0.0 : gains.reduce((a, b) => a + b) / gains.length;
    final avgLoss = losses.isEmpty ? 0.0 : losses.reduce((a, b) => a + b) / losses.length;

    if (avgLoss == 0) return 100.0;

    final rs = avgGain / avgLoss;
    return 100 - (100 / (1 + rs));
  }

  /// Génère une raison basée sur les indicateurs
  static String _generateReason(
    double priceChange24h,
    double volumeRatio,
    double rsi,
    double supportDistance,
    double resistanceDistance,
  ) {
    List<String> reasons = [];

    if (priceChange24h > 5) {
      reasons.add('Momentum positif fort sur 24h (+${priceChange24h.toStringAsFixed(1)}%)');
    } else if (priceChange24h < -5) {
      reasons.add('Momentum négatif sur 24h (${priceChange24h.toStringAsFixed(1)}%)');
    }

    if (volumeRatio > 1.5) {
      reasons.add('Volume de trading élevé (${(volumeRatio * 100).toStringAsFixed(0)}% au-dessus de la moyenne)');
    } else if (volumeRatio < 0.7) {
      reasons.add('Volume de trading faible');
    }

    if (rsi < 30) {
      reasons.add('Sursous-achat détecté (RSI: ${rsi.toStringAsFixed(1)})');
    } else if (rsi > 70) {
      reasons.add('Survente détectée (RSI: ${rsi.toStringAsFixed(1)})');
    }

    if (supportDistance < 5) {
      reasons.add('Prix proche du support, possible rebond');
    }

    if (resistanceDistance < 5) {
      reasons.add('Prix proche de la résistance, possible correction');
    }

    if (reasons.isEmpty) {
      reasons.add('Signaux techniques mixtes');
    }

    return reasons.join('. ') + '.';
  }
}
