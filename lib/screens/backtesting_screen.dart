import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import '../models/crypto_item.dart';
import '../services/cache_service.dart';
import 'package:fl_chart/fl_chart.dart';

enum InvestmentStrategy {
  buyAndHold('Buy and Hold', 'Achat unique au début de la période', Icons.trending_up),
  dca('DCA (Dollar Cost Averaging)', 'Investissement régulier à intervalles fixes', Icons.calendar_today),
  lumpSum('Lump Sum', 'Investissement en une seule fois', Icons.account_balance),
  valueAveraging('Value Averaging', 'Ajustement selon la valeur cible', Icons.tune);

  final String name;
  final String description;
  final IconData icon;

  const InvestmentStrategy(this.name, this.description, this.icon);
}

class BacktestingScreen extends StatefulWidget {
  final String Function(double) formatPrice;
  final Function(bool) toggleTheme;

  const BacktestingScreen({
    super.key,
    required this.formatPrice,
    required this.toggleTheme,
  });

  @override
  State<BacktestingScreen> createState() => _BacktestingScreenState();
}

class _BacktestingScreenState extends State<BacktestingScreen> {
  final _totalAmountController = TextEditingController(text: '1000');
  InvestmentStrategy _selectedStrategy = InvestmentStrategy.buyAndHold;
  DateTime _startDate = DateTime(2020, 1, 1);
  DateTime _endDate = DateTime.now();
  CryptoItem? _selectedCrypto;
  bool _isCalculating = false;
  Map<String, dynamic>? _result;
  String? _errorMessage;
  List<CryptoItem> _cryptos = [];
  bool _isLoadingCryptos = true;
  List<FlSpot> _chartData = [];
  
  // Paramètres spécifiques selon la stratégie
  int _dcaFrequency = 30; // Jours entre chaque investissement DCA
  double _valueAveragingTarget = 100; // Valeur cible pour value averaging

  @override
  void initState() {
    super.initState();
    _loadCryptos();
  }

  @override
  void dispose() {
    _totalAmountController.dispose();
    super.dispose();
  }

  Future<void> _loadCryptos() async {
    setState(() {
      _isLoadingCryptos = true;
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
            _isLoadingCryptos = false;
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
            _isLoadingCryptos = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingCryptos = false;
        });
      }
    }
  }

  Future<void> _selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2010, 1, 1),
      lastDate: _endDate.subtract(const Duration(days: 1)),
    );
    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  Future<void> _selectEndDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: _startDate.add(const Duration(days: 1)),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _endDate) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  Future<void> _selectCrypto() async {
    final crypto = await showDialog<CryptoItem>(
      context: context,
      builder: (context) => _CryptoSelectionDialog(
        cryptos: _cryptos,
        formatPrice: widget.formatPrice,
      ),
    );
    if (crypto != null) {
      setState(() {
        _selectedCrypto = crypto;
      });
    }
  }

  Future<void> _runBacktest() async {
    if (_selectedCrypto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une cryptomonnaie'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final totalAmount = double.tryParse(_totalAmountController.text);
    if (totalAmount == null || totalAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez entrer un montant valide'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isCalculating = true;
      _result = null;
      _errorMessage = null;
      _chartData = [];
    });

    try {
      // Calculer le nombre de jours
      final days = _endDate.difference(_startDate).inDays;
      if (days < 1) {
        setState(() {
          _errorMessage = 'La date de fin doit être après la date de début';
          _isCalculating = false;
        });
        return;
      }

      // Récupérer les données historiques
      final response = await http.get(
        Uri.parse(
          'https://api.coingecko.com/api/v3/coins/${_selectedCrypto!.id}/market_chart?vs_currency=usd&days=${days > 365 ? 365 : days}&interval=${days > 90 ? "daily" : "hourly"}',
        ),
      ).timeout(const Duration(seconds: 30)); // Timeout augmenté pour les connexions mobiles lentes

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final prices = data['prices'] as List;
        
        if (prices.isEmpty) {
          setState(() {
            _errorMessage = 'Données historiques indisponibles';
            _isCalculating = false;
          });
          return;
        }

        // Simuler la stratégie
        final simulationResult = _simulateStrategy(
          prices,
          totalAmount,
          days,
        );

        // Préparer les données pour le graphique
        final chartSpots = <FlSpot>[];
        for (int i = 0; i < simulationResult['portfolioValues'].length; i++) {
          chartSpots.add(FlSpot(i.toDouble(), simulationResult['portfolioValues'][i] as double));
        }

        if (mounted) {
          setState(() {
            _result = simulationResult;
            _chartData = chartSpots;
            _isCalculating = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Erreur lors de la récupération des données';
          _isCalculating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Erreur: ${e.toString()}';
          _isCalculating = false;
        });
      }
    }
  }

  Map<String, dynamic> _simulateStrategy(
    List prices,
    double totalAmount,
    int days,
  ) {
    final startPrice = (prices[0][1] as num).toDouble();
    final endPrice = (prices[prices.length - 1][1] as num).toDouble();
    
    double totalInvested = 0;
    double totalQuantity = 0;
    final portfolioValues = <double>[];
    final investmentDates = <DateTime>[];
    final investmentAmounts = <double>[];

    switch (_selectedStrategy) {
      case InvestmentStrategy.buyAndHold:
        // Achat unique au début
        totalInvested = totalAmount;
        totalQuantity = totalAmount / startPrice;
        investmentDates.add(DateTime.fromMillisecondsSinceEpoch(prices[0][0] as int));
        investmentAmounts.add(totalAmount);
        
        // Calculer la valeur du portefeuille à chaque point
        for (var priceData in prices) {
          final price = (priceData[1] as num).toDouble();
          portfolioValues.add(totalQuantity * price);
        }
        break;

      case InvestmentStrategy.dca:
        // Investissement régulier
        final numInvestments = (days / _dcaFrequency).ceil();
        final amountPerInvestment = totalAmount / numInvestments;
        int investmentIndex = 0;
        
        for (int i = 0; i < prices.length; i++) {
          final currentDate = DateTime.fromMillisecondsSinceEpoch(prices[i][0] as int);
          final daysSinceStart = currentDate.difference(DateTime.fromMillisecondsSinceEpoch(prices[0][0] as int)).inDays;
          
          // Investir tous les X jours
          if (daysSinceStart % _dcaFrequency == 0 && investmentIndex < numInvestments) {
            final price = (prices[i][1] as num).toDouble();
            totalInvested += amountPerInvestment;
            totalQuantity += amountPerInvestment / price;
            investmentDates.add(currentDate);
            investmentAmounts.add(amountPerInvestment);
            investmentIndex++;
          }
          
          final currentPrice = (prices[i][1] as num).toDouble();
          portfolioValues.add(totalQuantity * currentPrice);
        }
        break;

      case InvestmentStrategy.lumpSum:
        // Même chose que Buy and Hold
        totalInvested = totalAmount;
        totalQuantity = totalAmount / startPrice;
        investmentDates.add(DateTime.fromMillisecondsSinceEpoch(prices[0][0] as int));
        investmentAmounts.add(totalAmount);
        
        for (var priceData in prices) {
          final price = (priceData[1] as num).toDouble();
          portfolioValues.add(totalQuantity * price);
        }
        break;

      case InvestmentStrategy.valueAveraging:
        // Investir pour maintenir une valeur cible croissante
        double targetValue = _valueAveragingTarget;
        int investmentIndex = 0;
        
        for (int i = 0; i < prices.length; i++) {
          final currentDate = DateTime.fromMillisecondsSinceEpoch(prices[i][0] as int);
          final daysSinceStart = currentDate.difference(DateTime.fromMillisecondsSinceEpoch(prices[0][0] as int)).inDays;
          final currentPrice = (prices[i][1] as num).toDouble();
          final currentValue = totalQuantity * currentPrice;
          
          // Ajuster tous les X jours
          if (daysSinceStart % _dcaFrequency == 0 && totalInvested < totalAmount) {
            if (currentValue < targetValue) {
              final neededAmount = targetValue - currentValue;
              final availableAmount = (totalAmount - totalInvested).clamp(0.0, neededAmount);
              
              if (availableAmount > 0) {
                totalInvested += availableAmount;
                totalQuantity += availableAmount / currentPrice;
                investmentDates.add(currentDate);
                investmentAmounts.add(availableAmount);
              }
            }
            
            targetValue += _valueAveragingTarget; // Augmenter la cible
            investmentIndex++;
          }
          
          portfolioValues.add(totalQuantity * currentPrice);
        }
        break;
    }

    final finalValue = portfolioValues.last;
    final profitLoss = finalValue - totalInvested;
    final roi = (profitLoss / totalInvested) * 100;
    final multiplier = finalValue / totalInvested;

    return {
      'totalInvested': totalInvested,
      'finalValue': finalValue,
      'profitLoss': profitLoss,
      'roi': roi,
      'multiplier': multiplier,
      'totalQuantity': totalQuantity,
      'startPrice': startPrice,
      'endPrice': endPrice,
      'portfolioValues': portfolioValues,
      'investmentDates': investmentDates,
      'investmentAmounts': investmentAmounts,
      'numInvestments': investmentDates.length,
    };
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
          'Backtesting de Stratégies',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Testez vos stratégies',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Simulez différentes stratégies d\'investissement sur des données historiques pour voir laquelle aurait le mieux performé.',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.white70 : Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Stratégie
            Card(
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
                      'Stratégie d\'investissement',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...InvestmentStrategy.values.map((strategy) {
                      return RadioListTile<InvestmentStrategy>(
                        title: Text(strategy.name),
                        subtitle: Text(
                          strategy.description,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white70 : Colors.grey[700],
                          ),
                        ),
                        value: strategy,
                        groupValue: _selectedStrategy,
                        onChanged: (value) {
                          setState(() {
                            _selectedStrategy = value!;
                          });
                        },
                      );
                    }),
                    // Paramètres spécifiques
                    if (_selectedStrategy == InvestmentStrategy.dca ||
                        _selectedStrategy == InvestmentStrategy.valueAveraging) ...[
                      const Divider(),
                      Text(
                        'Fréquence d\'investissement (jours)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Slider(
                        value: _dcaFrequency.toDouble(),
                        min: 7,
                        max: 90,
                        divisions: 83,
                        label: '$_dcaFrequency jours',
                        onChanged: (value) {
                          setState(() {
                            _dcaFrequency = value.toInt();
                          });
                        },
                      ),
                    ],
                    if (_selectedStrategy == InvestmentStrategy.valueAveraging) ...[
                      const Divider(),
                      Text(
                        'Valeur cible par période (\$)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextField(
                        onChanged: (value) {
                          _valueAveragingTarget = double.tryParse(value) ?? 100;
                        },
                        decoration: InputDecoration(
                          hintText: '100',
                          prefixIcon: const Icon(Icons.attach_money),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Montant total
            Card(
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
                      'Montant total à investir',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _totalAmountController,
                      decoration: InputDecoration(
                        labelText: 'Montant total (USD)',
                        hintText: '1000',
                        prefixIcon: const Icon(Icons.attach_money),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Période
            Card(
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
                      'Période de test',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectStartDate(context),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'Date de début',
                                prefixIcon: const Icon(Icons.calendar_today),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                filled: true,
                                fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                              ),
                              child: Text(
                                '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectEndDate(context),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'Date de fin',
                                prefixIcon: const Icon(Icons.event),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                filled: true,
                                fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                              ),
                              child: Text(
                                '${_endDate.day}/${_endDate.month}/${_endDate.year}',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Crypto
            Card(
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
                      'Cryptomonnaie',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _isLoadingCryptos ? null : _selectCrypto,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey[800] : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                          ),
                        ),
                        child: _selectedCrypto == null
                            ? Row(
                                children: [
                                  const Icon(Icons.search),
                                  const SizedBox(width: 12),
                                  Text(
                                    _isLoadingCryptos
                                        ? 'Chargement...'
                                        : 'Sélectionner une cryptomonnaie',
                                    style: TextStyle(
                                      color: isDark ? Colors.white70 : Colors.grey[700],
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  if (_selectedCrypto!.imageUrl != null)
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundImage: NetworkImage(_selectedCrypto!.imageUrl!),
                                    )
                                  else
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: _selectedCrypto!.iconColor,
                                      child: Text(
                                        _selectedCrypto!.symbol[0],
                                        style: const TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _selectedCrypto!.name,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          _selectedCrypto!.symbol,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: isDark ? Colors.white70 : Colors.grey[700],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.arrow_drop_down),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Bouton lancer
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isCalculating ? null : _runBacktest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isCalculating
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Lancer le Backtest',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 24),
            // Résultats
            if (_errorMessage != null)
              Card(
                elevation: 4,
                color: Colors.red[50],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red[700]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: Colors.red[700]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (_result != null) _buildResultCard(_result!, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(Map<String, dynamic> result, bool isDark) {
    final profitLoss = result['profitLoss'] as double;
    final isProfit = profitLoss >= 0;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Résultats du Backtest',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.teal[700],
              ),
            ),
            const SizedBox(height: 20),
            // Graphique
            if (_chartData.isNotEmpty) ...[
              SizedBox(
                height: 250,
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(show: false),
                    titlesData: FlTitlesData(show: false),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: _chartData,
                        isCurved: true,
                        color: isProfit ? Colors.green : Colors.red,
                        barWidth: 3,
                        dotData: FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          color: (isProfit ? Colors.green : Colors.red)
                              .withOpacity(0.1),
                        ),
                      ),
                    ],
                    minY: _chartData.isEmpty
                        ? 0
                        : _chartData
                                .map((spot) => spot.y)
                                .reduce((a, b) => a < b ? a : b) *
                            0.95,
                    maxY: _chartData.isEmpty
                        ? 0
                        : _chartData
                                .map((spot) => spot.y)
                                .reduce((a, b) => a > b ? a : b) *
                            1.05,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            _buildResultRow(
              'Stratégie',
              _selectedStrategy.name,
              Icons.trending_up,
            ),
            const Divider(),
            _buildResultRow(
              'Montant investi',
              widget.formatPrice(result['totalInvested'] as double),
              Icons.attach_money,
            ),
            const Divider(),
            _buildResultRow(
              'Nombre d\'investissements',
              '${result['numInvestments']}',
              Icons.repeat,
            ),
            const Divider(),
            _buildResultRow(
              'Quantité finale',
              '${(result['totalQuantity'] as double).toStringAsFixed(8)} ${_selectedCrypto!.symbol}',
              Icons.account_balance_wallet,
            ),
            const Divider(),
            _buildResultRow(
              'Valeur finale',
              widget.formatPrice(result['finalValue'] as double),
              Icons.account_balance,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isProfit
                    ? Colors.green.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isProfit ? Colors.green : Colors.red,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isProfit ? Icons.trending_up : Icons.trending_down,
                            color: isProfit ? Colors.green[700] : Colors.red[700],
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Profit/Perte',
                            style: TextStyle(
                              fontSize: 18,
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
                            '${isProfit ? '+' : ''}${widget.formatPrice(profitLoss)}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: isProfit ? Colors.green[700] : Colors.red[700],
                            ),
                          ),
                          Text(
                            'ROI: ${isProfit ? '+' : ''}${(result['roi'] as double).toStringAsFixed(2)}%',
                            style: TextStyle(
                              fontSize: 14,
                              color: isProfit ? Colors.green[700] : Colors.red[700],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[800] : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          color: Colors.teal[700],
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Multiplicateur: ${(result['multiplier'] as double).toStringAsFixed(2)}x',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal[700],
                          ),
                        ),
                      ],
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

  Widget _buildResultRow(String label, String value, IconData icon) {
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

// Dialog pour sélectionner une crypto (réutilisé depuis investment_simulator)
class _CryptoSelectionDialog extends StatefulWidget {
  final List<CryptoItem> cryptos;
  final String Function(double) formatPrice;

  const _CryptoSelectionDialog({
    required this.cryptos,
    required this.formatPrice,
  });

  @override
  State<_CryptoSelectionDialog> createState() => _CryptoSelectionDialogState();
}

class _CryptoSelectionDialogState extends State<_CryptoSelectionDialog> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filteredCryptos = _searchQuery.isEmpty
        ? widget.cryptos
        : widget.cryptos.where((crypto) {
            return crypto.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                crypto.symbol.toLowerCase().contains(_searchQuery.toLowerCase());
          }).toList();

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Rechercher une cryptomonnaie...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: filteredCryptos.length,
                itemBuilder: (context, index) {
                  final crypto = filteredCryptos[index];
                  return ListTile(
                    leading: crypto.imageUrl != null
                        ? CircleAvatar(
                            backgroundImage: NetworkImage(crypto.imageUrl!),
                          )
                        : CircleAvatar(
                            backgroundColor: crypto.iconColor,
                            child: Text(
                              crypto.symbol[0],
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                    title: Text(crypto.name),
                    subtitle: Text(crypto.symbol),
                    trailing: Text(
                      widget.formatPrice(crypto.price),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onTap: () {
                      Navigator.of(context).pop(crypto);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
