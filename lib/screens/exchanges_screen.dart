import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ExchangesScreen extends StatefulWidget {
  final String cryptoId;
  final String cryptoName;

  const ExchangesScreen({
    super.key,
    required this.cryptoId,
    required this.cryptoName,
  });

  @override
  State<ExchangesScreen> createState() => _ExchangesScreenState();
}

class _ExchangesScreenState extends State<ExchangesScreen> {
  List<dynamic> _exchanges = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchExchanges();
  }

  Future<void> _fetchExchanges() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await http.get(
        Uri.parse(
          'https://api.coingecko.com/api/v3/coins/${widget.cryptoId}/tickers',
        ),
      ).timeout(const Duration(seconds: 30)); // Timeout augmenté pour les connexions mobiles lentes

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final tickers = data['tickers'] as List?;

        if (tickers != null && tickers.isNotEmpty) {
          // Grouper par exchange et prendre le meilleur prix
          final Map<String, dynamic> exchangeMap = {};
          for (var ticker in tickers) {
            final exchangeName = ticker['market']['name'] as String;
            if (!exchangeMap.containsKey(exchangeName)) {
              exchangeMap[exchangeName] = ticker;
            }
          }

          setState(() {
            _exchanges = exchangeMap.values.toList()
              ..sort((a, b) {
                final aVolume = (a['volume'] ?? 0).toDouble();
                final bVolume = (b['volume'] ?? 0).toDouble();
                return bVolume.compareTo(aVolume);
              });
            _isLoading = false;
          });
        } else {
          setState(() {
            _isLoading = false;
            _errorMessage = 'Aucune plateforme disponible';
          });
        }
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Impossible de charger les plateformes';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Erreur de connexion';
      });
    }
  }

  String _formatVolume(double? volume) {
    if (volume == null || volume == 0) return 'N/A';
    if (volume >= 1000000) {
      return '\$${(volume / 1000000).toStringAsFixed(2)}M';
    } else if (volume >= 1000) {
      return '\$${(volume / 1000).toStringAsFixed(2)}K';
    }
    return '\$${volume.toStringAsFixed(2)}';
  }

  String _formatPrice(double? price) {
    if (price == null) return 'N/A';
    if (price >= 1000) {
      return '\$${price.toStringAsFixed(2)}';
    } else if (price >= 1) {
      return '\$${price.toStringAsFixed(2)}';
    } else if (price >= 0.01) {
      return '\$${price.toStringAsFixed(4)}';
    } else {
      return '\$${price.toStringAsFixed(8)}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.teal[50],
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: Text(
          'Plateformes - ${widget.cryptoName}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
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
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.teal,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        style: TextStyle(
                          fontSize: 16,
                          color: isDark ? Colors.white70 : Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _fetchExchanges,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : _exchanges.isEmpty
                  ? Center(
                      child: Text(
                        'Aucune plateforme disponible',
                        style: TextStyle(
                          fontSize: 16,
                          color: isDark ? Colors.white70 : Colors.grey[700],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _fetchExchanges,
                      color: Colors.teal,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _exchanges.length,
                        itemBuilder: (context, index) {
                          final exchange = _exchanges[index];
                          final market = exchange['market'] as Map<String, dynamic>;
                          final exchangeName = market['name'] as String;
                          final base = exchange['base'] as String? ?? '';
                          final target = exchange['target'] as String? ?? '';
                          final lastPrice = (exchange['last'] as num?)?.toDouble();
                          final volume = (exchange['volume'] as num?)?.toDouble();
                          final trustScore = exchange['trust_score'] as String?;

                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: InkWell(
                              onTap: () {
                                final url = exchange['trade_url'] as String?;
                                if (url != null && url.isNotEmpty) {
                                  // Dans une vraie app, on ouvrirait l'URL
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('URL: $url'),
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                }
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                exchangeName,
                                                style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '$base / $target',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: isDark
                                                      ? Colors.white70
                                                      : Colors.grey[600],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (trustScore != null)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _getTrustScoreColor(
                                                      trustScore)
                                                  .withOpacity(0.2),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: _getTrustScoreColor(
                                                    trustScore),
                                              ),
                                            ),
                                            child: Text(
                                              trustScore.toUpperCase(),
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: _getTrustScoreColor(
                                                    trustScore),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildInfoColumn(
                                            'Prix',
                                            _formatPrice(lastPrice),
                                            Icons.attach_money,
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildInfoColumn(
                                            'Volume 24h',
                                            _formatVolume(volume),
                                            Icons.bar_chart,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }

  Widget _buildInfoColumn(String label, String value, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.teal),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Color _getTrustScoreColor(String score) {
    switch (score.toLowerCase()) {
      case 'green':
        return Colors.green;
      case 'yellow':
        return Colors.yellow[700]!;
      case 'red':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
