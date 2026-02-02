import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:fl_chart/fl_chart.dart';
import '../models/crypto_item.dart';
import 'exchanges_screen.dart';
import '../services/cache_service.dart';
import '../services/transaction_service.dart';
import '../widgets/add_transaction_dialog.dart';

class CryptoDetailScreen extends StatefulWidget {
  final CryptoItem crypto;
  final String Function(double) formatPrice;

  const CryptoDetailScreen({
    super.key,
    required this.crypto,
    required this.formatPrice,
  });

  @override
  State<CryptoDetailScreen> createState() => _CryptoDetailScreenState();
}

class _CryptoDetailScreenState extends State<CryptoDetailScreen> {
  Map<String, dynamic>? _cryptoDetail;
  List<FlSpot> _priceData = [];
  String _selectedPeriod = '7d';
  bool _isLoadingDetail = true;
  bool _isLoadingChart = false;
  String? _errorMessage;

  Timer? _refreshTimer;
  
  // Données de transaction
  double? _averagePurchasePrice;
  double _totalQuantity = 0;
  double _totalCost = 0;
  Map<String, double>? _profitLoss;
  bool _isLoadingTransactions = false;

  @override
  void initState() {
    super.initState();
    _loadCachedDetail(); // Charger depuis le cache d'abord
    _fetchCryptoDetail(); // Mettre à jour en arrière-plan
    _loadCachedPriceHistory('7d'); // Charger l'historique depuis le cache
    _fetchPriceHistory('7d'); // Mettre à jour en arrière-plan
    _loadTransactionData(); // Charger les données de transaction
    
    // Rafraîchissement automatique toutes les 30 secondes
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) {
        _fetchCryptoDetail();
        _fetchPriceHistory(_selectedPeriod);
        _loadTransactionData(); // Rafraîchir aussi les transactions
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadCachedDetail() async {
    final cachedDetail = await CacheService.loadCryptoDetail(widget.crypto.id);
    if (cachedDetail != null && mounted) {
      setState(() {
        _cryptoDetail = cachedDetail;
        _isLoadingDetail = false;
      });
    }
  }

  Future<void> _loadCachedPriceHistory(String period) async {
    final cachedHistory = await CacheService.loadPriceHistory(widget.crypto.id, period);
    if (cachedHistory != null && mounted) {
      final prices = cachedHistory['prices'] as List?;
      if (prices != null && prices.isNotEmpty) {
        int days = period == '30d' ? 30 : (period == '365d' ? 365 : 7);
        List<FlSpot> spots = [];
        
        if (days == 365) {
          final step = (prices.length / 100).ceil();
          for (int i = 0; i < prices.length; i += step) {
            if (i < prices.length) {
              spots.add(FlSpot(
                i.toDouble(),
                (prices[i][1] as num).toDouble(),
              ));
            }
          }
        } else {
          spots = prices.asMap().entries.map((entry) {
            return FlSpot(
              entry.key.toDouble(),
              (entry.value[1] as num).toDouble(),
            );
          }).toList();
        }

        setState(() {
          _priceData = spots;
          _isLoadingChart = false;
        });
      }
    }
  }

  Future<void> _fetchCryptoDetail() async {
    try {
      final response = await http.get(
        Uri.parse('https://api.coingecko.com/api/v3/coins/${widget.crypto.id}'),
      ).timeout(const Duration(seconds: 30)); // Timeout augmenté pour les connexions mobiles lentes

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Sauvegarder en cache
        await CacheService.saveCryptoDetail(widget.crypto.id, data);
        
        if (mounted) {
          setState(() {
            _cryptoDetail = data;
            _isLoadingDetail = false;
          });
        }
      } else {
        setState(() {
          _isLoadingDetail = false;
          _errorMessage = 'Impossible de charger les détails';
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingDetail = false;
        _errorMessage = 'Erreur de connexion';
      });
    }
  }

  Future<void> _fetchPriceHistory(String period) async {
    setState(() {
      _selectedPeriod = period;
    });
    
    // Charger depuis le cache d'abord
    final hasCache = await CacheService.loadPriceHistory(widget.crypto.id, period);
    if (hasCache != null) {
      await _loadCachedPriceHistory(period);
    } else if (mounted) {
      setState(() {
        _isLoadingChart = true;
      });
    }

    try {
      String url;
      if (period == '1h') {
        url = 'https://api.coingecko.com/api/v3/coins/${widget.crypto.id}/market_chart?vs_currency=usd&days=1';
      } else if (period == '24h') {
        url = 'https://api.coingecko.com/api/v3/coins/${widget.crypto.id}/market_chart?vs_currency=usd&days=1';
      } else {
        int days = 7;
        if (period == '30d') days = 30;
        if (period == '365d') days = 365;
        url = 'https://api.coingecko.com/api/v3/coins/${widget.crypto.id}/market_chart?vs_currency=usd&days=$days';
      }

      final response = await http.get(
        Uri.parse(url),
      ).timeout(const Duration(seconds: 30)); // Timeout augmenté pour les connexions mobiles lentes

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Sauvegarder en cache
        await CacheService.savePriceHistory(widget.crypto.id, period, data);
        
        final prices = data['prices'] as List;

        List<FlSpot> spots = [];
        
        if (period == '1h') {
          // Pour 1h, prendre seulement la dernière heure de données
          final now = DateTime.now().millisecondsSinceEpoch;
          final oneHourAgo = now - (60 * 60 * 1000);
          final recentPrices = prices.where((p) => (p[0] as int) >= oneHourAgo).toList();
          
          if (recentPrices.isNotEmpty) {
            spots = recentPrices.asMap().entries.map((entry) {
              return FlSpot(
                entry.key.toDouble(),
                (entry.value[1] as num).toDouble(),
              );
            }).toList();
          } else {
            // Si pas assez de données, prendre les dernières 60 minutes
            final last60 = prices.length > 60 ? prices.sublist(prices.length - 60) : prices;
            spots = last60.asMap().entries.map((entry) {
              return FlSpot(
                entry.key.toDouble(),
                (entry.value[1] as num).toDouble(),
              );
            }).toList();
          }
        } else if (period == '24h') {
          // Pour 24h, prendre seulement les dernières 24 heures
          final now = DateTime.now().millisecondsSinceEpoch;
          final oneDayAgo = now - (24 * 60 * 60 * 1000);
          final recentPrices = prices.where((p) => (p[0] as int) >= oneDayAgo).toList();
          
          if (recentPrices.isNotEmpty) {
            // Agrégation pour limiter le nombre de points
            final step = (recentPrices.length / 100).ceil();
            for (int i = 0; i < recentPrices.length; i += step) {
              if (i < recentPrices.length) {
                spots.add(FlSpot(
                  (i / step).toDouble(),
                  (recentPrices[i][1] as num).toDouble(),
                ));
              }
            }
          } else {
            // Fallback : prendre les dernières données
            final lastData = prices.length > 100 ? prices.sublist(prices.length - 100) : prices;
            final step = (lastData.length / 100).ceil();
            for (int i = 0; i < lastData.length; i += step) {
              if (i < lastData.length) {
                spots.add(FlSpot(
                  (i / step).toDouble(),
                  (lastData[i][1] as num).toDouble(),
                ));
              }
            }
          }
        } else {
          int days = period == '30d' ? 30 : (period == '365d' ? 365 : 7);
          
          if (days == 365) {
            // Agrégation pour 365 jours
            final step = (prices.length / 100).ceil();
            for (int i = 0; i < prices.length; i += step) {
              if (i < prices.length) {
                spots.add(FlSpot(
                  i.toDouble(),
                  (prices[i][1] as num).toDouble(),
                ));
              }
            }
          } else {
            spots = prices.asMap().entries.map((entry) {
              return FlSpot(
                entry.key.toDouble(),
                (entry.value[1] as num).toDouble(),
              );
            }).toList();
          }
        }

        if (mounted) {
          setState(() {
            _priceData = spots;
            _isLoadingChart = false;
          });
        }
      } else {
        setState(() {
          _isLoadingChart = false;
          _errorMessage = 'Données indisponibles';
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingChart = false;
        _errorMessage = 'Erreur de chargement';
      });
    }
  }

  String _cleanDescription(String? description) {
    if (description == null || description.isEmpty) {
      return 'Aucune description disponible.';
    }
    // Nettoyer le HTML basique
    return description
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll(RegExp(r'\n+'), '\n')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final marketData = _cryptoDetail?['market_data'];

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.teal[50],
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: Text(
          widget.crypto.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoadingDetail
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // En-tête avec prix
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.crypto.symbol,
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.teal[700],
                                    ),
                                  ),
                                  Text(
                                    widget.formatPrice(widget.crypto.price),
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: widget.crypto.isPositive
                                      ? Colors.green.withOpacity(0.15)
                                      : Colors.red.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: widget.crypto.isPositive
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      widget.crypto.isPositive
                                          ? Icons.arrow_upward
                                          : Icons.arrow_downward,
                                      size: 16,
                                      color: widget.crypto.isPositive
                                          ? Colors.green[700]
                                          : Colors.red[700],
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${widget.crypto.isPositive ? '+' : ''}${widget.crypto.change.toStringAsFixed(2)}%',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: widget.crypto.isPositive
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
                  const SizedBox(height: 16),
                  // Section Prix moyen d'achat
                  _buildPurchasePriceSection(isDark),
                  const SizedBox(height: 16),
                  // Statistiques
                  if (marketData != null) ...[
                    _buildStatsSection(marketData, isDark),
                    const SizedBox(height: 16),
                  ],
                  // Graphique
                  _buildChartSection(isDark),
                  const SizedBox(height: 16),
                  // Description
                  if (_cryptoDetail != null) ...[
                    _buildDescriptionSection(isDark),
                    const SizedBox(height: 16),
                  ],
                  // Bouton Exchanges
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ExchangesScreen(
                            cryptoId: widget.crypto.id,
                            cryptoName: widget.crypto.name,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.swap_horiz),
                    label: const Text('Voir les plateformes d\'échange'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatsSection(Map<String, dynamic> marketData, bool isDark) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Statistiques',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildStatRow(
              'Market Cap',
              _formatLargeNumber(marketData['market_cap']?['usd'] ?? 0),
              Icons.attach_money,
            ),
            _buildStatRow(
              'Volume 24h',
              _formatLargeNumber(marketData['total_volume']?['usd'] ?? 0),
              Icons.bar_chart,
            ),
            _buildStatRow(
              'Offre en circulation',
              _formatNumber(marketData['circulating_supply'] ?? 0),
              Icons.circle,
            ),
            if (marketData['total_supply'] != null)
              _buildStatRow(
                'Offre totale',
                _formatNumber(marketData['total_supply'] ?? 0),
                Icons.all_inclusive,
              ),
            _buildStatRow(
              'Plus haut 24h',
              widget.formatPrice(
                (marketData['high_24h']?['usd'] ?? 0).toDouble(),
              ),
              Icons.trending_up,
            ),
            _buildStatRow(
              'Plus bas 24h',
              widget.formatPrice(
                (marketData['low_24h']?['usd'] ?? 0).toDouble(),
              ),
              Icons.trending_down,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.teal),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartSection(bool isDark) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Historique des prix',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            // Boutons de période
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildPeriodButton('1h', '1h'),
                  const SizedBox(width: 8),
                  _buildPeriodButton('24h', '24h'),
                  const SizedBox(width: 8),
                  _buildPeriodButton('7d', '7j'),
                  const SizedBox(width: 8),
                  _buildPeriodButton('30d', '30j'),
                  const SizedBox(width: 8),
                  _buildPeriodButton('365d', '1an'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Graphique
            SizedBox(
              height: 250,
              child: _isLoadingChart
                  ? const Center(child: CircularProgressIndicator())
                  : _priceData.isEmpty
                      ? Center(
                          child: Text(
                            _errorMessage ?? 'Données indisponibles',
                            style: TextStyle(
                              color: isDark ? Colors.white70 : Colors.grey[700],
                            ),
                          ),
                        )
                      : LineChart(
                          LineChartData(
                            gridData: FlGridData(show: false),
                            titlesData: FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: _priceData,
                                isCurved: true,
                                color: widget.crypto.isPositive
                                    ? Colors.green
                                    : Colors.red,
                                barWidth: 3,
                                dotData: FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: (widget.crypto.isPositive
                                          ? Colors.green
                                          : Colors.red)
                                      .withOpacity(0.1),
                                ),
                              ),
                            ],
                            minY: _priceData.isEmpty
                                ? 0
                                : _priceData
                                        .map((spot) => spot.y)
                                        .reduce((a, b) => a < b ? a : b) *
                                    0.95,
                            maxY: _priceData.isEmpty
                                ? 0
                                : _priceData
                                        .map((spot) => spot.y)
                                        .reduce((a, b) => a > b ? a : b) *
                                    1.05,
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodButton(String period, String label) {
    final isSelected = _selectedPeriod == period;
    return ElevatedButton(
      onPressed: () => _fetchPriceHistory(period),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.teal : Colors.grey[300],
        foregroundColor: isSelected ? Colors.white : Colors.black87,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      child: Text(label),
    );
  }

  Widget _buildDescriptionSection(bool isDark) {
    final description = _cryptoDetail?['description']?['en'] ??
        _cryptoDetail?['description']?['fr'] ??
        '';
    final cleanedDescription = _cleanDescription(description);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              cleanedDescription,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: isDark ? Colors.white70 : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatLargeNumber(num value) {
    if (value >= 1000000000000) {
      return '\$${(value / 1000000000000).toStringAsFixed(2)}T';
    } else if (value >= 1000000000) {
      return '\$${(value / 1000000000).toStringAsFixed(2)}B';
    } else if (value >= 1000000) {
      return '\$${(value / 1000000).toStringAsFixed(2)}M';
    }
    return '\$${value.toStringAsFixed(2)}';
  }

  String _formatNumber(num value) {
    if (value >= 1000000000) {
      return '${(value / 1000000000).toStringAsFixed(2)}B';
    } else if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(2)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(2)}K';
    }
    return value.toStringAsFixed(0);
  }

  Future<void> _loadTransactionData() async {
    setState(() {
      _isLoadingTransactions = true;
    });

    try {
      final averagePrice = await TransactionService.getAveragePurchasePrice(widget.crypto.id);
      final totalQuantity = await TransactionService.getTotalQuantity(widget.crypto.id);
      final totalCost = await TransactionService.getTotalCost(widget.crypto.id);
      final profitLoss = await TransactionService.getProfitLoss(widget.crypto.id, widget.crypto.price);

      if (mounted) {
        setState(() {
          _averagePurchasePrice = averagePrice;
          _totalQuantity = totalQuantity;
          _totalCost = totalCost;
          _profitLoss = profitLoss;
          _isLoadingTransactions = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingTransactions = false;
        });
      }
    }
  }

  Future<void> _showAddTransactionDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AddTransactionDialog(
        cryptoId: widget.crypto.id,
        cryptoName: widget.crypto.name,
        cryptoSymbol: widget.crypto.symbol,
        currentPrice: widget.crypto.price,
      ),
    );

    if (result == true) {
      // Recharger les données de transaction après ajout
      _loadTransactionData();
    }
  }

  Widget _buildPurchasePriceSection(bool isDark) {
    if (_isLoadingTransactions) {
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_averagePurchasePrice == null || _totalQuantity == 0) {
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Mes Investissements',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    color: Colors.teal,
                    onPressed: _showAddTransactionDialog,
                    tooltip: 'Ajouter un achat',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.wallet_outlined,
                      size: 48,
                      color: isDark ? Colors.white54 : Colors.grey[400],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Aucun achat enregistré',
                      style: TextStyle(
                        fontSize: 16,
                        color: isDark ? Colors.white70 : Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: _showAddTransactionDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('Ajouter un achat'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final profitLoss = _profitLoss!;
    final isProfit = profitLoss['profitLoss']! >= 0;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Mes Investissements',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  color: Colors.teal,
                  onPressed: _showAddTransactionDialog,
                  tooltip: 'Ajouter un achat',
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInvestmentRow(
              'Quantité possédée',
              '${_totalQuantity.toStringAsFixed(8)} ${widget.crypto.symbol}',
              Icons.account_balance_wallet,
            ),
            const Divider(),
            _buildInvestmentRow(
              'Prix moyen d\'achat',
              widget.formatPrice(_averagePurchasePrice!),
              Icons.trending_up,
            ),
            const Divider(),
            _buildInvestmentRow(
              'Coût total',
              widget.formatPrice(_totalCost),
              Icons.attach_money,
            ),
            const Divider(),
            _buildInvestmentRow(
              'Valeur actuelle',
              widget.formatPrice(profitLoss['currentValue']!),
              Icons.account_balance,
            ),
            const Divider(),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isProfit
                    ? Colors.green.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isProfit ? Colors.green : Colors.red,
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        isProfit ? Icons.arrow_upward : Icons.arrow_downward,
                        color: isProfit ? Colors.green[700] : Colors.red[700],
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Profit/Perte',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isProfit ? Colors.green[700] : Colors.red[700],
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${isProfit ? '+' : ''}${widget.formatPrice(profitLoss['profitLoss']!)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isProfit ? Colors.green[700] : Colors.red[700],
                        ),
                      ),
                      Text(
                        '${isProfit ? '+' : ''}${profitLoss['profitLossPercent']!.toStringAsFixed(2)}%',
                        style: TextStyle(
                          fontSize: 14,
                          color: isProfit ? Colors.green[700] : Colors.red[700],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvestmentRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.teal),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
