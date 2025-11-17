import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GlobalStatsScreen extends StatefulWidget {
  final Map<String, dynamic> globalStats;
  final Function(bool) toggleTheme;

  const GlobalStatsScreen({
    Key? key,
    required this.globalStats,
    required this.toggleTheme,
  }) : super(key: key);

  @override
  State<GlobalStatsScreen> createState() => _GlobalStatsScreenState();
}

class _GlobalStatsScreenState extends State<GlobalStatsScreen> {
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('darkMode') ?? false;
    });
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

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      color: _isDarkMode ? Colors.white70 : Colors.grey[700],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: _isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDominanceCard() {
    final btcDominance =
        widget.globalStats['market_cap_percentage']?['btc'] ?? 0.0;
    final ethDominance =
        widget.globalStats['market_cap_percentage']?['eth'] ?? 0.0;
    final otherDominance = 100 - btcDominance - ethDominance;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dominance du Marché',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 20,
              child: Row(
                children: [
                  Expanded(
                    flex: btcDominance.toInt(),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          bottomLeft: Radius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: ethDominance.toInt(),
                    child: Container(color: Colors.grey),
                  ),
                  Expanded(
                    flex: otherDominance.toInt(),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(4),
                          bottomRight: Radius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildLegendItem(
              'BTC: ${btcDominance.toStringAsFixed(1)}%',
              Colors.orange,
            ),
            _buildLegendItem(
              'ETH: ${ethDominance.toStringAsFixed(1)}%',
              Colors.grey,
            ),
            _buildLegendItem(
              'Autres: ${otherDominance.toStringAsFixed(1)}%',
              Colors.blue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: _isDarkMode ? Colors.white70 : Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final marketCap = widget.globalStats['total_market_cap']?['usd'] ?? 0;
    final volume24h = widget.globalStats['total_volume']?['usd'] ?? 0;
    final activeCryptos = widget.globalStats['active_cryptocurrencies'] ?? 0;
    final marketCapChange24h =
        widget.globalStats['market_cap_change_percentage_24h_usd'] ?? 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques Globales'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              widget.toggleTheme(!_isDarkMode);
              setState(() {
                _isDarkMode = !_isDarkMode;
              });
            },
            tooltip: _isDarkMode ? 'Mode clair' : 'Mode sombre',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _isDarkMode
                ? [Colors.grey[900]!, Colors.grey[800]!]
                : [Colors.teal[50]!, Colors.teal[100]!],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildStatCard(
                'Capitalisation Marchande Totale',
                _formatLargeNumber(marketCap),
                Icons.attach_money,
                Colors.green,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Volume 24h',
                      _formatLargeNumber(volume24h),
                      Icons.bar_chart,
                      Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Cryptomonnaies Actives',
                      activeCryptos.toString(),
                      Icons.currency_bitcoin,
                      Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (marketCapChange24h != 0)
                _buildStatCard(
                  'Variation 24h',
                  '${marketCapChange24h.toStringAsFixed(2)}%',
                  marketCapChange24h >= 0
                      ? Icons.arrow_upward
                      : Icons.arrow_downward,
                  marketCapChange24h >= 0 ? Colors.green : Colors.red,
                ),
              const SizedBox(height: 16),
              _buildDominanceCard(),
              const SizedBox(height: 24),
              const Text(
                'Données fournies par CoinGecko API',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
