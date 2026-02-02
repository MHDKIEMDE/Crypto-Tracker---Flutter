import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math';
import '../models/crypto_item.dart';
import '../services/cache_service.dart';
import 'package:fl_chart/fl_chart.dart';

enum TrendType {
  bullish('Hausse', 'La crypto monte en valeur', Colors.green, Icons.trending_up),
  bearish('Baisse', 'La crypto baisse en valeur', Colors.red, Icons.trending_down),
  sideways('Stable', 'La crypto reste stable', Colors.orange, Icons.trending_flat),
  volatile('Volatile', 'La crypto varie beaucoup', Colors.purple, Icons.show_chart);

  final String label;
  final String description;
  final Color color;
  final IconData icon;

  const TrendType(this.label, this.description, this.color, this.icon);
}

class TrendAnalysis {
  final CryptoItem crypto;
  final TrendType trend;
  final double strength; // 0-100
  final String explanation;
  final List<String> indicators;
  final String educationalNote;

  TrendAnalysis({
    required this.crypto,
    required this.trend,
    required this.strength,
    required this.explanation,
    required this.indicators,
    required this.educationalNote,
  });
}

class TrendAnalysisScreen extends StatefulWidget {
  final String Function(double) formatPrice;
  final Function(bool) toggleTheme;

  const TrendAnalysisScreen({
    super.key,
    required this.formatPrice,
    required this.toggleTheme,
  });

  @override
  State<TrendAnalysisScreen> createState() => _TrendAnalysisScreenState();
}

class _TrendAnalysisScreenState extends State<TrendAnalysisScreen> {
  List<CryptoItem> _cryptos = [];
  List<TrendAnalysis> _analyses = [];
  bool _isLoading = true;
  String? _errorMessage;
  CryptoItem? _selectedCrypto;
  TrendAnalysis? _selectedAnalysis;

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
          _analyzeAllTrends();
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
          _analyzeAllTrends();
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

  Future<void> _analyzeAllTrends() async {
    setState(() {
      _analyses = [];
    });

    for (var crypto in _cryptos.take(20)) {
      try {
        final analysis = await _analyzeTrend(crypto);
        if (mounted) {
          setState(() {
            _analyses.add(analysis);
          });
        }
      } catch (e) {
        // Ignorer les erreurs individuelles
      }
    }
  }

  Future<TrendAnalysis> _analyzeTrend(CryptoItem crypto) async {
    try {
      // Récupérer les données historiques (7 jours)
      final response = await http.get(
        Uri.parse(
          'https://api.coingecko.com/api/v3/coins/${crypto.id}/market_chart?vs_currency=usd&days=7&interval=daily',
        ),
      ).timeout(const Duration(seconds: 30)); // Timeout augmenté pour les connexions mobiles lentes

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final prices = data['prices'] as List;
        
        if (prices.length < 2) {
          return _createDefaultAnalysis(crypto);
        }

        // Analyser la tendance
        final priceValues = prices.map((p) => (p[1] as num).toDouble()).toList();
        final firstPrice = priceValues.first;
        final lastPrice = priceValues.last;
        final priceChange = ((lastPrice - firstPrice) / firstPrice) * 100;

        // Calculer la volatilité
        double volatility = 0;
        if (priceValues.length > 1) {
          double sumSquaredDiff = 0;
          double avgPrice = priceValues.reduce((a, b) => a + b) / priceValues.length;
          for (var price in priceValues) {
            sumSquaredDiff += (price - avgPrice) * (price - avgPrice);
          }
          volatility = sqrt(sumSquaredDiff / priceValues.length) / avgPrice * 100;
        }

        // Déterminer le type de tendance
        TrendType trend;
        double strength;
        String explanation;
        List<String> indicators = [];
        String educationalNote;

        if (volatility > 15) {
          trend = TrendType.volatile;
          strength = volatility.clamp(0, 100);
          explanation = '${crypto.name} montre une grande volatilité. Le prix varie beaucoup d\'un jour à l\'autre.';
          indicators.add('Volatilité élevée: ${volatility.toStringAsFixed(1)}%');
          educationalNote = '💡 La volatilité signifie que le prix change beaucoup. C\'est normal pour les cryptomonnaies, mais cela peut être risqué pour les débutants.';
        } else if (priceChange > 5) {
          trend = TrendType.bullish;
          strength = priceChange.clamp(0, 100);
          explanation = '${crypto.name} est en hausse. Le prix a augmenté de ${priceChange.toStringAsFixed(1)}% sur 7 jours.';
          indicators.add('Hausse: +${priceChange.toStringAsFixed(1)}%');
          educationalNote = '💡 Une tendance haussière signifie que les investisseurs sont optimistes. Cependant, les prix peuvent toujours baisser rapidement.';
        } else if (priceChange < -5) {
          trend = TrendType.bearish;
          strength = priceChange.abs().clamp(0, 100);
          explanation = '${crypto.name} est en baisse. Le prix a diminué de ${priceChange.abs().toStringAsFixed(1)}% sur 7 jours.';
          indicators.add('Baisse: ${priceChange.toStringAsFixed(1)}%');
          educationalNote = '💡 Une tendance baissière peut être une opportunité d\'achat pour certains, mais attention : "ne jamais essayer d\'attraper un couteau qui tombe".';
        } else {
          trend = TrendType.sideways;
          strength = 50;
          explanation = '${crypto.name} reste stable. Le prix n\'a pas beaucoup changé récemment.';
          indicators.add('Stable: ${priceChange.toStringAsFixed(1)}%');
          educationalNote = '💡 Une période stable peut signifier que le marché se consolide avant un mouvement important. C\'est un bon moment pour apprendre sans trop de stress.';
        }

        // Ajouter des indicateurs supplémentaires
        if (crypto.change > 0) {
          indicators.add('Variation 24h: +${crypto.change.toStringAsFixed(2)}%');
        } else {
          indicators.add('Variation 24h: ${crypto.change.toStringAsFixed(2)}%');
        }

        return TrendAnalysis(
          crypto: crypto,
          trend: trend,
          strength: strength,
          explanation: explanation,
          indicators: indicators,
          educationalNote: educationalNote,
        );
      }
    } catch (e) {
      return _createDefaultAnalysis(crypto);
    }

    return _createDefaultAnalysis(crypto);
  }

  TrendAnalysis _createDefaultAnalysis(CryptoItem crypto) {
    final trend = crypto.isPositive ? TrendType.bullish : TrendType.bearish;
    return TrendAnalysis(
      crypto: crypto,
      trend: trend,
      strength: crypto.change.abs(),
      explanation: '${crypto.name} ${crypto.isPositive ? "est en hausse" : "est en baisse"} avec une variation de ${crypto.change.toStringAsFixed(2)}% sur 24h.',
      indicators: ['Variation 24h: ${crypto.isPositive ? "+" : ""}${crypto.change.toStringAsFixed(2)}%'],
      educationalNote: '💡 Les données historiques détaillées ne sont pas disponibles pour le moment. Cette analyse est basée sur la variation récente.',
    );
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
          'Analyse de Tendances',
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
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
              ),
            )
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        style: const TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadCryptos,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // En-tête éducatif
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      color: Colors.teal.withOpacity(0.1),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.school, color: Colors.teal[700]),
                              const SizedBox(width: 8),
                              Text(
                                'Comprendre les Tendances',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.teal[700],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Les tendances montrent la direction générale du prix. Apprenez à les reconnaître pour mieux comprendre le marché.',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.white70 : Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Liste des analyses
                    Expanded(
                      child: _analyses.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.analytics_outlined,
                                    size: 64,
                                    color: isDark ? Colors.white54 : Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Aucune analyse disponible',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: isDark ? Colors.white70 : Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _analyses.length,
                              itemBuilder: (context, index) {
                                final analysis = _analyses[index];
                                return _buildAnalysisCard(analysis, isDark);
                              },
                            ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildAnalysisCard(TrendAnalysis analysis, bool isDark) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedCrypto = analysis.crypto;
            _selectedAnalysis = analysis;
          });
          _showDetailDialog(analysis, isDark);
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Icône de la crypto
                  if (analysis.crypto.imageUrl != null)
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: NetworkImage(analysis.crypto.imageUrl!),
                    )
                  else
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: analysis.crypto.iconColor,
                      child: Text(
                        analysis.crypto.symbol[0],
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          analysis.crypto.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          analysis.crypto.symbol,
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
                      color: analysis.trend.color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: analysis.trend.color,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          analysis.trend.icon,
                          size: 16,
                          color: analysis.trend.color,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          analysis.trend.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: analysis.trend.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Explication simple
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: analysis.trend.color.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 20,
                      color: analysis.trend.color,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        analysis.explanation,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white70 : Colors.grey[800],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Note éducative
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.blue.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 20,
                      color: Colors.blue[700],
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        analysis.educationalNote,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.blue[900],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Indicateurs
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: analysis.indicators.map((indicator) {
                  return Chip(
                    label: Text(
                      indicator,
                      style: const TextStyle(fontSize: 12),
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

  void _showDetailDialog(TrendAnalysis analysis, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (analysis.crypto.imageUrl != null)
                      CircleAvatar(
                        radius: 30,
                        backgroundImage: NetworkImage(analysis.crypto.imageUrl!),
                      )
                    else
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: analysis.crypto.iconColor,
                        child: Text(
                          analysis.crypto.symbol[0],
                          style: const TextStyle(color: Colors.white, fontSize: 20),
                        ),
                      ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            analysis.crypto.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            analysis.crypto.symbol,
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.white70 : Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Type de tendance
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: analysis.trend.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: analysis.trend.color,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            analysis.trend.icon,
                            size: 32,
                            color: analysis.trend.color,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tendance: ${analysis.trend.label}',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: analysis.trend.color,
                                  ),
                                ),
                                Text(
                                  analysis.trend.description,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white70 : Colors.grey[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: analysis.strength / 100,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(analysis.trend.color),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Force: ${analysis.strength.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white70 : Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Explication détaillée
                Text(
                  'Explication',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal[700],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  analysis.explanation,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 16),
                // Note éducative
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.blue.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.school,
                            color: Colors.blue[700],
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Leçon',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[700],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        analysis.educationalNote,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue[900],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Indicateurs
                Text(
                  'Indicateurs',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal[700],
                  ),
                ),
                const SizedBox(height: 8),
                ...analysis.indicators.map((indicator) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, size: 16, color: Colors.teal),
                        const SizedBox(width: 8),
                        Text(
                          indicator,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),
                // Prix actuel
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[800] : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Prix actuel',
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        widget.formatPrice(analysis.crypto.price),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
