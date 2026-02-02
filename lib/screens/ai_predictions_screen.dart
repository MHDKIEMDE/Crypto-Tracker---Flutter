import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math';
import '../models/crypto_item.dart';
import '../services/cache_service.dart';
import 'crypto_detail_screen.dart';
import 'package:fl_chart/fl_chart.dart';

class AIPrediction {
  final CryptoItem crypto;
  final double predictedPrice;
  final double confidence; // 0-100
  final String trend; // 'bullish', 'bearish', 'neutral'
  final List<String> indicators;
  final String aiExplanation;
  final DateTime predictionDate;

  AIPrediction({
    required this.crypto,
    required this.predictedPrice,
    required this.confidence,
    required this.trend,
    required this.indicators,
    required this.aiExplanation,
    required this.predictionDate,
  });
}

class AIPredictionsScreen extends StatefulWidget {
  final String Function(double) formatPrice;
  final Function(bool) toggleTheme;

  const AIPredictionsScreen({
    super.key,
    required this.formatPrice,
    required this.toggleTheme,
  });

  @override
  State<AIPredictionsScreen> createState() => _AIPredictionsScreenState();
}

class _AIPredictionsScreenState extends State<AIPredictionsScreen> {
  List<CryptoItem> _cryptos = [];
  List<AIPrediction> _predictions = [];
  bool _isLoading = true;
  bool _isGenerating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCryptos();
  }

  Future<void> _loadCryptos() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final cachedCryptos = await CacheService.loadCryptos();
      if (cachedCryptos != null && cachedCryptos.isNotEmpty) {
        final List<CryptoItem> cryptos = cachedCryptos.map((json) {
          final change = (json['price_change_percentage_24h'] ?? 0.0).toDouble();
          return CryptoItem(
            id: json['id'],
            rank: json['market_cap_rank'] ?? 0,
            name: json['name'],
            symbol: json['symbol'].toUpperCase(),
            price: (json['current_price'] ?? 0.0).toDouble(),
            marketCap: _formatMarketCap(json['market_cap'] ?? 0),
            change: change,
            iconColor: Colors.teal,
            isPositive: change >= 0,
            imageUrl: json['image'] as String?,
          );
        }).toList();

        if (mounted) {
          setState(() {
            _cryptos = cryptos;
            _isLoading = false;
          });
        }
      }

      final response = await http.get(
        Uri.parse(
          'https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=100&page=1&sparkline=false',
        ),
      ).timeout(const Duration(seconds: 30)); // Timeout augmenté pour les connexions mobiles lentes

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        await CacheService.saveCryptos(data);
        
        final List<CryptoItem> cryptos = data.map((json) {
          final change = (json['price_change_percentage_24h'] ?? 0.0).toDouble();
          return CryptoItem(
            id: json['id'],
            rank: json['market_cap_rank'] ?? 0,
            name: json['name'],
            symbol: json['symbol'].toUpperCase(),
            price: (json['current_price'] ?? 0.0).toDouble(),
            marketCap: _formatMarketCap(json['market_cap'] ?? 0),
            change: change,
            iconColor: Colors.teal,
            isPositive: change >= 0,
            imageUrl: json['image'] as String?,
          );
        }).toList();

        if (mounted) {
          setState(() {
            _cryptos = cryptos;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Erreur de chargement: ${e.toString()}';
        });
      }
    }
  }

  Future<void> _generatePredictions() async {
    setState(() {
      _isGenerating = true;
      _predictions = [];
    });

    final List<AIPrediction> predictions = [];

    // Analyser les top 20 cryptos
    for (var crypto in _cryptos.take(20)) {
      try {
        final prediction = await _analyzeCrypto(crypto);
        if (prediction != null) {
          predictions.add(prediction);
        }
      } catch (e) {
        // Ignorer les erreurs individuelles
      }
    }

    // Trier par confiance décroissante
    predictions.sort((a, b) => b.confidence.compareTo(a.confidence));

    if (mounted) {
      setState(() {
        _predictions = predictions;
        _isGenerating = false;
      });
    }
  }

  Future<AIPrediction?> _analyzeCrypto(CryptoItem crypto) async {
    try {
      // Récupérer les données détaillées
      final detailResponse = await http.get(
        Uri.parse(
          'https://api.coingecko.com/api/v3/coins/${crypto.id}?localization=false&tickers=false&market_data=true&community_data=false&developer_data=false&sparkline=false',
        ),
      ).timeout(const Duration(seconds: 20)); // Timeout augmenté pour les connexions mobiles lentes

      // Récupérer les données historiques
      final chartResponse = await http.get(
        Uri.parse(
          'https://api.coingecko.com/api/v3/coins/${crypto.id}/market_chart?vs_currency=usd&days=30&interval=daily',
        ),
      ).timeout(const Duration(seconds: 20)); // Timeout augmenté pour les connexions mobiles lentes

      if (detailResponse.statusCode == 200 && chartResponse.statusCode == 200) {
        final detailData = json.decode(detailResponse.body);
        final chartData = json.decode(chartResponse.body);
        
        final marketData = detailData['market_data'];
        final currentPrice = (marketData['current_price']?['usd'] ?? 0.0).toDouble();
        final priceChange24h = (marketData['price_change_percentage_24h'] ?? 0.0).toDouble();
        final priceChange7d = (marketData['price_change_percentage_7d'] ?? 0.0).toDouble();
        final volume24h = (marketData['total_volume']?['usd'] ?? 0).toDouble();
        final marketCap = (marketData['market_cap']?['usd'] ?? 0).toDouble();
        
        final prices = chartData['prices'] as List;
        
        // Calculer des indicateurs techniques
        final rsi = _calculateRSI(prices);
        final movingAverage = _calculateMovingAverage(prices);
        final volatility = _calculateVolatility(prices);
        
        // Algorithme de prédiction basé sur plusieurs facteurs
        double predictionScore = 0;
        List<String> indicators = [];
        String trend = 'neutral';
        
        // Analyse de tendance (40%)
        if (priceChange24h > 5 && priceChange7d > 10) {
          predictionScore += 40;
          trend = 'bullish';
          indicators.add('Tendance haussière forte');
        } else if (priceChange24h < -5 && priceChange7d < -10) {
          predictionScore -= 40;
          trend = 'bearish';
          indicators.add('Tendance baissière');
        } else {
          indicators.add('Tendance neutre');
        }
        
        // RSI (30%)
        if (rsi < 30) {
          predictionScore += 30;
          indicators.add('Survente détectée (opportunité)');
        } else if (rsi > 70) {
          predictionScore -= 30;
          indicators.add('Surachat détecté (risque)');
        }
        
        // Volume (20%)
        final volumeRatio = volume24h / (marketCap / 100);
        if (volumeRatio > 5) {
          predictionScore += 20;
          indicators.add('Volume de trading élevé');
        } else if (volumeRatio < 1) {
          predictionScore -= 20;
          indicators.add('Volume de trading faible');
        }
        
        // Volatilité (10%)
        if (volatility > 20) {
          predictionScore -= 10;
          indicators.add('Volatilité élevée');
        }
        
        // Calculer le prix prédit
        final priceChangePercent = predictionScore / 10; // Convertir score en %
        final predictedPrice = currentPrice * (1 + priceChangePercent / 100);
        
        // Confiance basée sur la cohérence des indicateurs
        double confidence = 50;
        if (indicators.length >= 3) {
          confidence = 60 + (predictionScore.abs() / 2).clamp(0, 40);
        }
        
        // Explication IA
        String explanation = _generateAIExplanation(
          crypto,
          trend,
          predictionScore,
          indicators,
        );
        
        return AIPrediction(
          crypto: crypto,
          predictedPrice: predictedPrice,
          confidence: confidence.clamp(0, 100),
          trend: trend,
          indicators: indicators,
          aiExplanation: explanation,
          predictionDate: DateTime.now(),
        );
      }
    } catch (e) {
      return null;
    }
    
    return null;
  }

  double _calculateRSI(List prices) {
    if (prices.length < 14) return 50.0;
    
    List<double> changes = [];
    for (int i = 1; i < prices.length; i++) {
      changes.add((prices[i][1] as num).toDouble() - (prices[i-1][1] as num).toDouble());
    }
    
    double avgGain = 0;
    double avgLoss = 0;
    
    for (int i = 0; i < min(14, changes.length); i++) {
      if (changes[i] > 0) {
        avgGain += changes[i];
      } else {
        avgLoss += changes[i].abs();
      }
    }
    
    if (changes.length < 14) return 50.0;
    
    avgGain /= 14;
    avgLoss /= 14;
    
    for (int i = 14; i < changes.length; i++) {
      double gain = 0;
      double loss = 0;
      if (changes[i] > 0) {
        gain = changes[i];
      } else {
        loss = changes[i].abs();
      }
      avgGain = (avgGain * 13 + gain) / 14;
      avgLoss = (avgLoss * 13 + loss) / 14;
    }
    
    if (avgLoss == 0) return 100.0;
    double rs = avgGain / avgLoss;
    return 100 - (100 / (1 + rs));
  }

  double _calculateMovingAverage(List prices) {
    if (prices.isEmpty) return 0;
    double sum = 0;
    for (var price in prices) {
      sum += (price[1] as num).toDouble();
    }
    return sum / prices.length;
  }

  double _calculateVolatility(List prices) {
    if (prices.length < 2) return 0;
    
    final values = prices.map((p) => (p[1] as num).toDouble()).toList();
    double mean = values.reduce((a, b) => a + b) / values.length;
    
    double variance = 0;
    for (var value in values) {
      variance += (value - mean) * (value - mean);
    }
    variance /= values.length;
    
    return sqrt(variance) / mean * 100;
  }

  String _generateAIExplanation(
    CryptoItem crypto,
    String trend,
    double score,
    List<String> indicators,
  ) {
    if (trend == 'bullish' && score > 50) {
      return 'L\'analyse IA suggère une tendance haussière pour ${crypto.name}. Les indicateurs techniques montrent des signaux positifs, mais rappelez-vous que les prédictions ne sont pas garanties.';
    } else if (trend == 'bearish' && score < -30) {
      return 'L\'analyse IA détecte une tendance baissière pour ${crypto.name}. La prudence est recommandée. Les marchés crypto sont très volatiles.';
    } else {
      return 'L\'analyse IA indique une tendance neutre pour ${crypto.name}. Les indicateurs sont mitigés. Surveillez les évolutions du marché.';
    }
  }

  String _formatMarketCap(num value) {
    if (value >= 1000000000000) {
      return '\$${(value / 1000000000000).toStringAsFixed(2)}T';
    } else if (value >= 1000000000) {
      return '\$${(value / 1000000000).toStringAsFixed(2)}B';
    } else if (value >= 1000000) {
      return '\$${(value / 1000000).toStringAsFixed(2)}M';
    }
    return '\$${value.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.teal[50],
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text(
          'Prédictions IA',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => widget.toggleTheme(!isDark),
            tooltip: isDark ? 'Mode clair' : 'Mode sombre',
          ),
        ],
      ),
      body: Column(
        children: [
          // Disclaimer
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.orange.withOpacity(0.1),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.warning_amber, color: Colors.orange[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '⚠️ Avertissement Important',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[700],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Les prédictions IA sont basées sur des algorithmes et des données historiques. Elles ne constituent PAS des conseils financiers et ne garantissent PAS les résultats futurs. Investissez toujours avec prudence et ne risquez que ce que vous pouvez vous permettre de perdre.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.orange[900],
                  ),
                ),
              ],
            ),
          ),
          // Bouton générer
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isGenerating ? null : _generatePredictions,
                icon: _isGenerating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.psychology),
                label: Text(
                  _isGenerating
                      ? 'Génération en cours...'
                      : 'Générer les Prédictions IA',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
          // Liste des prédictions
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
                    ),
                  )
                : _predictions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.psychology_outlined,
                              size: 64,
                              color: isDark ? Colors.white54 : Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Aucune prédiction générée',
                              style: TextStyle(
                                fontSize: 16,
                                color: isDark ? Colors.white70 : Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Cliquez sur le bouton pour générer des prédictions',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark ? Colors.white60 : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _predictions.length,
                        itemBuilder: (context, index) {
                          final prediction = _predictions[index];
                          return _buildPredictionCard(prediction, isDark);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionCard(AIPrediction prediction, bool isDark) {
    final isBullish = prediction.trend == 'bullish';
    final priceChange = ((prediction.predictedPrice - prediction.crypto.price) /
            prediction.crypto.price) *
        100;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CryptoDetailScreen(
                crypto: prediction.crypto,
                formatPrice: widget.formatPrice,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Icône crypto
                  if (prediction.crypto.imageUrl != null)
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: NetworkImage(prediction.crypto.imageUrl!),
                    )
                  else
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: prediction.crypto.iconColor,
                      child: Text(
                        prediction.crypto.symbol[0],
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prediction.crypto.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          prediction.crypto.symbol,
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white70 : Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Badge de tendance
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isBullish
                          ? Colors.green.withOpacity(0.1)
                          : prediction.trend == 'bearish'
                              ? Colors.red.withOpacity(0.1)
                              : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isBullish
                            ? Colors.green
                            : prediction.trend == 'bearish'
                                ? Colors.red
                                : Colors.orange,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isBullish
                              ? Icons.trending_up
                              : prediction.trend == 'bearish'
                                  ? Icons.trending_down
                                  : Icons.trending_flat,
                          size: 16,
                          color: isBullish
                              ? Colors.green[700]
                              : prediction.trend == 'bearish'
                                  ? Colors.red[700]
                                  : Colors.orange[700],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isBullish
                              ? 'Hausse'
                              : prediction.trend == 'bearish'
                                  ? 'Baisse'
                                  : 'Neutre',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isBullish
                                ? Colors.green[700]
                                : prediction.trend == 'bearish'
                                    ? Colors.red[700]
                                    : Colors.orange[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Prix actuel vs prédit
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Prix actuel',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white70 : Colors.grey[700],
                        ),
                      ),
                      Text(
                        widget.formatPrice(prediction.crypto.price),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Prix prédit',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white70 : Colors.grey[700],
                        ),
                      ),
                      Text(
                        widget.formatPrice(prediction.predictedPrice),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isBullish ? Colors.green[700] : Colors.red[700],
                        ),
                      ),
                      Text(
                        '${priceChange > 0 ? '+' : ''}${priceChange.toStringAsFixed(2)}%',
                        style: TextStyle(
                          fontSize: 12,
                          color: isBullish ? Colors.green[700] : Colors.red[700],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Confiance
              Row(
                children: [
                  Icon(Icons.psychology, size: 16, color: Colors.purple[700]),
                  const SizedBox(width: 4),
                  Text(
                    'Confiance IA: ${prediction.confidence.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple[700],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: prediction.confidence / 100,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(Colors.purple),
              ),
              const SizedBox(height: 16),
              // Explication IA
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.purple.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome, size: 16, color: Colors.purple[700]),
                        const SizedBox(width: 4),
                        Text(
                          'Analyse IA',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      prediction.aiExplanation,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.purple[900],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Indicateurs
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: prediction.indicators.map((indicator) {
                  return Chip(
                    label: Text(
                      indicator,
                      style: const TextStyle(fontSize: 11),
                    ),
                    backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                    padding: EdgeInsets.zero,
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
