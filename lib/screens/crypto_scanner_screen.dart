import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/crypto_item.dart';
import '../services/cache_service.dart';
import 'crypto_detail_screen.dart';

enum ScannerCriteria {
  highVolume('Volume élevé', 'Cryptos avec un volume de trading élevé', Icons.bar_chart),
  rapidGrowth('Croissance rapide', 'Cryptos en forte hausse récente', Icons.trending_up),
  lowMarketCap('Petite capitalisation', 'Cryptos avec potentiel de croissance', Icons.rocket_launch),
  newListings('Nouvelles listées', 'Cryptos récemment ajoutées', Icons.new_releases),
  highVolatility('Haute volatilité', 'Cryptos très volatiles (risqué)', Icons.show_chart);

  final String label;
  final String description;
  final IconData icon;

  const ScannerCriteria(this.label, this.description, this.icon);
}

class PromisingCrypto {
  final CryptoItem crypto;
  final double score; // 0-100
  final List<String> reasons;
  final ScannerCriteria criteria;

  PromisingCrypto({
    required this.crypto,
    required this.score,
    required this.reasons,
    required this.criteria,
  });
}

class CryptoScannerScreen extends StatefulWidget {
  final String Function(double) formatPrice;
  final Function(bool) toggleTheme;

  const CryptoScannerScreen({
    super.key,
    required this.formatPrice,
    required this.toggleTheme,
  });

  @override
  State<CryptoScannerScreen> createState() => _CryptoScannerScreenState();
}

class _CryptoScannerScreenState extends State<CryptoScannerScreen> {
  List<CryptoItem> _allCryptos = [];
  List<PromisingCrypto> _promisingCryptos = [];
  ScannerCriteria _selectedCriteria = ScannerCriteria.rapidGrowth;
  bool _isLoading = true;
  bool _isScanning = false;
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
      // Charger depuis le cache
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
            _allCryptos = cryptos;
            _isLoading = false;
          });
          _scanCryptos();
        }
      }

      // Charger plus de cryptos depuis l'API (jusqu'à 250 pour avoir plus de choix)
      final List<CryptoItem> allCryptos = [];
      for (int page = 1; page <= 3; page++) {
        try {
          final response = await http.get(
            Uri.parse(
              'https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=100&page=$page&sparkline=false',
            ),
          ).timeout(const Duration(seconds: 30)); // Timeout augmenté pour les connexions mobiles lentes

          if (response.statusCode == 200) {
            final List<dynamic> data = json.decode(response.body);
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
            allCryptos.addAll(cryptos);
          }
        } catch (e) {
          // Continuer même si une page échoue
        }
      }

      if (mounted) {
        setState(() {
          _allCryptos = allCryptos.isNotEmpty ? allCryptos : _allCryptos;
          _isLoading = false;
        });
        _scanCryptos();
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

  Future<void> _scanCryptos() async {
    setState(() {
      _isScanning = true;
      _promisingCryptos = [];
    });

    // Simuler un scan (dans un vrai cas, on ferait des calculs plus complexes)
    await Future.delayed(const Duration(milliseconds: 500));

    final List<PromisingCrypto> promising = [];

    for (var crypto in _allCryptos) {
      try {
        // Récupérer plus de données pour chaque crypto
        final response = await http.get(
          Uri.parse(
            'https://api.coingecko.com/api/v3/coins/${crypto.id}?localization=false&tickers=false&market_data=true&community_data=false&developer_data=false&sparkline=false',
          ),
        ).timeout(const Duration(seconds: 20)); // Timeout augmenté pour les connexions mobiles lentes

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final marketData = data['market_data'];
          
          final volume24h = (marketData['total_volume']?['usd'] ?? 0).toDouble();
          final marketCap = (marketData['market_cap']?['usd'] ?? 0).toDouble();
          final priceChange24h = (marketData['price_change_percentage_24h'] ?? 0).toDouble();
          final priceChange7d = (marketData['price_change_percentage_7d'] ?? 0).toDouble();
          final priceChange30d = (marketData['price_change_percentage_30d'] ?? 0).toDouble();
          
          double score = 0;
          List<String> reasons = [];

          switch (_selectedCriteria) {
            case ScannerCriteria.highVolume:
              if (volume24h > 10000000) {
                score = (volume24h / 1000000000).clamp(0, 100);
                reasons.add('Volume 24h élevé: \$${(volume24h / 1000000).toStringAsFixed(1)}M');
              }
              break;

            case ScannerCriteria.rapidGrowth:
              if (priceChange24h > 10 || priceChange7d > 20) {
                score = (priceChange24h + priceChange7d / 2).clamp(0, 100);
                reasons.add('Hausse 24h: +${priceChange24h.toStringAsFixed(1)}%');
                if (priceChange7d > 0) {
                  reasons.add('Hausse 7j: +${priceChange7d.toStringAsFixed(1)}%');
                }
              }
              break;

            case ScannerCriteria.lowMarketCap:
              if (marketCap > 0 && marketCap < 1000000000 && crypto.rank > 50) {
                score = (100 - (marketCap / 10000000000).clamp(0, 100)).toDouble();
                reasons.add('Petite capitalisation: \$${(marketCap / 1000000).toStringAsFixed(1)}M');
                reasons.add('Rang: #${crypto.rank}');
              }
              break;

            case ScannerCriteria.newListings:
              // On considère les cryptos avec un rang élevé comme potentiellement nouvelles
              if (crypto.rank > 100 && crypto.rank < 500) {
                score = (500 - crypto.rank) / 4;
                reasons.add('Rang: #${crypto.rank}');
                reasons.add('Potentiellement récente');
              }
              break;

            case ScannerCriteria.highVolatility:
              final volatility = (priceChange24h.abs() + priceChange7d.abs() / 2);
              if (volatility > 15) {
                score = volatility.clamp(0, 100);
                reasons.add('Volatilité élevée: ${volatility.toStringAsFixed(1)}%');
                reasons.add('Variation 24h: ${priceChange24h.toStringAsFixed(1)}%');
              }
              break;
          }

          if (score > 30) {
            promising.add(PromisingCrypto(
              crypto: crypto,
              score: score,
              reasons: reasons,
              criteria: _selectedCriteria,
            ));
          }
        }
      } catch (e) {
        // Ignorer les erreurs individuelles
      }
    }

    // Trier par score décroissant
    promising.sort((a, b) => b.score.compareTo(a.score));

    if (mounted) {
      setState(() {
        _promisingCryptos = promising.take(20).toList();
        _isScanning = false;
      });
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
          'Scanner de Cryptos Prometteuses',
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
          : Column(
              children: [
                // Critères de scan
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.teal.withOpacity(0.1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.search, color: Colors.teal[700]),
                          const SizedBox(width: 8),
                          Text(
                            'Critères de scan',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.teal[700],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 50,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: ScannerCriteria.values.map((criteria) {
                            final isSelected = _selectedCriteria == criteria;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                selected: isSelected,
                                label: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      criteria.icon,
                                      size: 16,
                                      color: isSelected ? Colors.white : Colors.teal,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(criteria.label),
                                  ],
                                ),
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedCriteria = criteria;
                                  });
                                  _scanCryptos();
                                },
                                selectedColor: Colors.teal,
                                checkmarkColor: Colors.white,
                                backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _selectedCriteria.description,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white70 : Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
                // Résultats
                Expanded(
                  child: _isScanning
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 16),
                              Text('Scan en cours...'),
                            ],
                          ),
                        )
                      : _promisingCryptos.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 64,
                                    color: isDark ? Colors.white54 : Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Aucune crypto prometteuse trouvée',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: isDark ? Colors.white70 : Colors.grey[700],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ElevatedButton(
                                    onPressed: _scanCryptos,
                                    child: const Text('Relancer le scan'),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _promisingCryptos.length,
                              itemBuilder: (context, index) {
                                final promising = _promisingCryptos[index];
                                return _buildPromisingCryptoCard(promising, isDark);
                              },
                            ),
                ),
              ],
            ),
    );
  }

  Widget _buildPromisingCryptoCard(PromisingCrypto promising, bool isDark) {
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
                crypto: promising.crypto,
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
                  if (promising.crypto.imageUrl != null)
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: NetworkImage(promising.crypto.imageUrl!),
                    )
                  else
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: promising.crypto.iconColor,
                      child: Text(
                        promising.crypto.symbol[0],
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          promising.crypto.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          promising.crypto.symbol,
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white70 : Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Score
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.teal.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.teal,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Score',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.teal[700],
                          ),
                        ),
                        Text(
                          '${promising.score.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Raisons
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, size: 16, color: Colors.blue[700]),
                        const SizedBox(width: 4),
                        Text(
                          'Pourquoi cette crypto ?',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...promising.reasons.map((reason) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Icon(Icons.check_circle, size: 14, color: Colors.blue[700]),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                reason,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue[900],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Prix et variation
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Prix',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white70 : Colors.grey[700],
                        ),
                      ),
                      Text(
                        widget.formatPrice(promising.crypto.price),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: promising.crypto.isPositive
                          ? Colors.green.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          promising.crypto.isPositive
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          size: 16,
                          color: promising.crypto.isPositive
                              ? Colors.green[700]
                              : Colors.red[700],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${promising.crypto.isPositive ? '+' : ''}${promising.crypto.change.toStringAsFixed(2)}%',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: promising.crypto.isPositive
                                ? Colors.green[700]
                                : Colors.red[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
