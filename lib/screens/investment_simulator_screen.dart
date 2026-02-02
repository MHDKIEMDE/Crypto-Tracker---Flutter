import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import '../models/crypto_item.dart';
import '../services/cache_service.dart';

class InvestmentSimulatorScreen extends StatefulWidget {
  final String Function(double) formatPrice;
  final Function(bool) toggleTheme;

  const InvestmentSimulatorScreen({
    super.key,
    required this.formatPrice,
    required this.toggleTheme,
  });

  @override
  State<InvestmentSimulatorScreen> createState() => _InvestmentSimulatorScreenState();
}

class _InvestmentSimulatorScreenState extends State<InvestmentSimulatorScreen> {
  final _amountController = TextEditingController(text: '100');
  DateTime _selectedDate = DateTime(2020, 1, 1);
  CryptoItem? _selectedCrypto;
  bool _isCalculating = false;
  Map<String, dynamic>? _result;
  String? _errorMessage;
  List<CryptoItem> _cryptos = [];
  bool _isLoadingCryptos = true;

  @override
  void initState() {
    super.initState();
    _loadCryptos();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _loadCryptos() async {
    setState(() {
      _isLoadingCryptos = true;
    });

    try {
      // Charger depuis le cache d'abord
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

      // Mettre à jour depuis l'API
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

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2010, 1, 1),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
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

  Future<void> _calculateInvestment() async {
    if (_selectedCrypto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une cryptomonnaie'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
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
    });

    try {
      // Calculer le nombre de jours depuis la date sélectionnée
      final now = DateTime.now();
      final daysSince = now.difference(_selectedDate).inDays;
      
      if (daysSince < 1) {
        setState(() {
          _errorMessage = 'La date doit être dans le passé';
          _isCalculating = false;
        });
        return;
      }

      // Récupérer le prix historique
      // Formater la date au format DD-MM-YYYY avec des zéros devant (ex: 01-01-2020)
      final day = _selectedDate.day.toString().padLeft(2, '0');
      final month = _selectedDate.month.toString().padLeft(2, '0');
      final year = _selectedDate.year.toString();
      final dateString = '$day-$month-$year';
      
      final apiUrl = 'https://api.coingecko.com/api/v3/coins/${_selectedCrypto!.id}/history?date=$dateString';
      
      final response = await http.get(
        Uri.parse(apiUrl),
      ).timeout(const Duration(seconds: 30)); // Timeout augmenté pour les connexions mobiles lentes

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final historicalPrice = data['market_data']?['current_price']?['usd'];
        
        if (historicalPrice == null) {
          setState(() {
            _errorMessage = 'Données historiques indisponibles pour cette date. Veuillez essayer une autre date.';
            _isCalculating = false;
          });
          return;
        }

        final historicalPriceValue = (historicalPrice as num).toDouble();
        final currentPrice = _selectedCrypto!.price;
        
        // Calculer les résultats
        final quantity = amount / historicalPriceValue;
        final currentValue = quantity * currentPrice;
        final profitLoss = currentValue - amount;
        final profitLossPercent = ((currentPrice - historicalPriceValue) / historicalPriceValue) * 100;
        final multiplier = currentPrice / historicalPriceValue;

        if (mounted) {
          setState(() {
            _result = {
              'amount': amount,
              'historicalPrice': historicalPriceValue,
              'currentPrice': currentPrice,
              'quantity': quantity,
              'currentValue': currentValue,
              'profitLoss': profitLoss,
              'profitLossPercent': profitLossPercent,
              'multiplier': multiplier,
              'days': daysSince,
            };
            _isCalculating = false;
          });
        }
      } else if (response.statusCode == 404) {
        setState(() {
          _errorMessage = 'Cryptomonnaie ou date non trouvée. Veuillez vérifier la date (format: DD-MM-YYYY)';
          _isCalculating = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Erreur API (${response.statusCode}): ${response.reasonPhrase ?? "Erreur inconnue"}';
          _isCalculating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        String errorMsg = 'Erreur lors de la récupération des données';
        if (e.toString().contains('Failed to fetch') || e.toString().contains('ClientException')) {
          errorMsg = 'Erreur de connexion. Vérifiez votre connexion internet et réessayez.';
        } else if (e.toString().contains('TimeoutException')) {
          errorMsg = 'La requête a pris trop de temps. Veuillez réessayer.';
        } else {
          errorMsg = 'Erreur: ${e.toString()}';
        }
        setState(() {
          _errorMessage = errorMsg;
          _isCalculating = false;
        });
      }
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
          'Simulateur d\'Investissement',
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
                      'Et si j\'avais investi...',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Calculez ce qu\'aurait rapporté un investissement dans une cryptomonnaie à une date donnée.',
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
            // Montant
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
                      'Montant investi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _amountController,
                      decoration: InputDecoration(
                        labelText: 'Montant (USD)',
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
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Date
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
                      'Date d\'investissement',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => _selectDate(context),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Date',
                          prefixIcon: const Icon(Icons.calendar_today),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                        ),
                        child: Text(
                          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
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
            // Bouton calculer
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isCalculating ? null : _calculateInvestment,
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
                        'Calculer',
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
              'Résultats',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.teal[700],
              ),
            ),
            const SizedBox(height: 20),
            _buildResultRow(
              'Investissement initial',
              widget.formatPrice(result['amount'] as double),
              Icons.attach_money,
            ),
            const Divider(),
            _buildResultRow(
              'Prix à l\'époque',
              widget.formatPrice(result['historicalPrice'] as double),
              Icons.history,
            ),
            const Divider(),
            _buildResultRow(
              'Prix actuel',
              widget.formatPrice(result['currentPrice'] as double),
              Icons.trending_up,
            ),
            const Divider(),
            _buildResultRow(
              'Quantité acquise',
              '${(result['quantity'] as double).toStringAsFixed(8)} ${_selectedCrypto!.symbol}',
              Icons.account_balance_wallet,
            ),
            const Divider(),
            _buildResultRow(
              'Valeur actuelle',
              widget.formatPrice(result['currentValue'] as double),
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
                            '${isProfit ? '+' : ''}${(result['profitLossPercent'] as double).toStringAsFixed(2)}%',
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
                  const SizedBox(height: 8),
                  Text(
                    'Sur ${result['days']} jours (${(result['days'] / 365).toStringAsFixed(1)} ans)',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white70 : Colors.grey[700],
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

// Dialog pour sélectionner une crypto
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
