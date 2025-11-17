import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/auth_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/advice_screen.dart';
import 'screens/education_screen.dart';
import 'screens/global_stats_screen.dart';
import 'models/crypto_item.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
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

  void toggleTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', isDark);
    setState(() {
      _isDarkMode = isDark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Colors.teal,
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.light(
          primary: Colors.teal,
          secondary: Colors.teal[700]!,
        ),
      ),
      darkTheme: ThemeData(
        primaryColor: Colors.teal,
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: Colors.teal,
          secondary: Colors.teal[300]!,
          surface: Colors.grey[900]!,
          background: Colors.grey[900]!,
        ),
      ),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: SplashScreen(toggleTheme: toggleTheme),
    );
  }
}

class SplashScreen extends StatefulWidget {
  final Function(bool) toggleTheme;

  const SplashScreen({super.key, required this.toggleTheme});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _opacityController;
  late AnimationController _rotateController;

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _opacityController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _rotateController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );

    _scaleController.forward();
    _opacityController.forward();
    _rotateController.forward();

    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) =>
                CryptoTrackerApp(toggleTheme: widget.toggleTheme),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _opacityController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.teal[900]!, Colors.teal[700]!, Colors.teal[600]!],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RotationTransition(
                turns: Tween(begin: 0.0, end: 1.0).animate(
                  CurvedAnimation(
                    parent: _rotateController,
                    curve: Curves.linear,
                  ),
                ),
                child: ScaleTransition(
                  scale: Tween(begin: 0.5, end: 1.0).animate(
                    CurvedAnimation(
                      parent: _scaleController,
                      curve: Curves.elasticOut,
                    ),
                  ),
                  child: FadeTransition(
                    opacity: Tween(begin: 0.0, end: 1.0).animate(
                      CurvedAnimation(
                        parent: _opacityController,
                        curve: Curves.easeIn,
                      ),
                    ),
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.teal.withOpacity(0.8),
                            blurRadius: 40,
                            spreadRadius: 8,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'images/logo_.png',
                          fit: BoxFit.cover,
                          width: 140,
                          height: 140,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 50),
              FadeTransition(
                opacity: Tween(begin: 0.0, end: 1.0).animate(
                  CurvedAnimation(
                    parent: _opacityController,
                    curve: Curves.easeIn,
                  ),
                ),
                child: const Text(
                  'Crypto Tracker',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FadeTransition(
                opacity: Tween(begin: 0.0, end: 1.0).animate(
                  CurvedAnimation(
                    parent: _opacityController,
                    curve: Curves.easeIn,
                  ),
                ),
                child: const Text(
                  'Suivez vos cryptomonnaies en temps réel',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 70),
              ScaleTransition(
                scale: Tween(begin: 0.8, end: 1.0).animate(
                  CurvedAnimation(
                    parent: _scaleController,
                    curve: Curves.elasticOut,
                  ),
                ),
                child: const SizedBox(
                  width: 50,
                  height: 50,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    strokeWidth: 4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CryptoTrackerApp extends StatelessWidget {
  final Function(bool) toggleTheme;

  const CryptoTrackerApp({super.key, required this.toggleTheme});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: CryptoTrackerPage(toggleTheme: toggleTheme));
  }
}

class CryptoTrackerPage extends StatefulWidget {
  final Function(bool) toggleTheme;

  const CryptoTrackerPage({super.key, required this.toggleTheme});

  @override
  State<CryptoTrackerPage> createState() => _CryptoTrackerPageState();
}

class _CryptoTrackerPageState extends State<CryptoTrackerPage>
    with SingleTickerProviderStateMixin {
  List<CryptoItem> cryptos = [];
  bool isLoading = true;
  String? errorMessage;
  String selectedCurrency = 'usd';
  String selectedLanguage = 'fr'; // 'fr' ou 'en'
  final TextEditingController _searchController = TextEditingController();
  List<CryptoItem> filteredCryptos = [];
  Set<String> favorites = {};
  int currentTab = 0; // 0: Toutes
  bool showOnlyFavorites = false;
  Map<String, dynamic>? globalStats;
  late TabController _tabController;
  late ScrollController _greenScrollController;
  late ScrollController _redScrollController;
  Timer? _greenScrollTimer;
  Timer? _redScrollTimer;

  final Map<String, String> currencyMap = {
    'usd': 'USD (\$)',
    'eur': 'EUR (€)',
    'xof': 'FRANC CFA (Fr)',
  };

  final Map<String, double> conversionRates = {
    'usd': 1.0,
    'eur': 0.92,
    'xof': 655.957,
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 1,
      vsync: this,
      initialIndex: currentTab,
    );
    _loadLanguagePreference().then((_) {
      fetchCryptoData();
      fetchGlobalStats();
    });
    _loadFavorites();
    _searchController.addListener(_filterCryptos);

    _greenScrollController = ScrollController();
    _redScrollController = ScrollController();
    _startAutoScrollCarousels();
  }

  Future<void> _loadLanguagePreference() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = prefs.getString('language') ?? 'fr';
    });
  }

  Future<void> _changeLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
    setState(() {
      selectedLanguage = lang;
    });
    // Recharger les données avec la nouvelle langue
    fetchCryptoData();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      favorites = (prefs.getStringList('favorites') ?? []).toSet();
    });
  }

  Future<void> _toggleFavorite(String cryptoId) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (favorites.contains(cryptoId)) {
        favorites.remove(cryptoId);
      } else {
        favorites.add(cryptoId);
      }
    });
    await prefs.setStringList('favorites', favorites.toList());
  }

  Future<void> fetchGlobalStats() async {
    try {
      final url = 'https://api.coingecko.com/api/v3/global';
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 30));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          globalStats = data['data'];
        });
      }
    } catch (e) {
      // Erreur silencieuse pour les stats globales
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _greenScrollTimer?.cancel();
    _redScrollTimer?.cancel();
    _greenScrollController.dispose();
    _redScrollController.dispose();
    super.dispose();
  }

  void _filterCryptos() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        filteredCryptos = cryptos;
      } else {
        filteredCryptos = cryptos
            .where(
              (crypto) =>
                  crypto.name.toLowerCase().contains(query) ||
                  crypto.symbol.toLowerCase().contains(query),
            )
            .toList();
      }
    });
  }

  String _formatPrice(double price) {
    double convertedPrice = price * (conversionRates[selectedCurrency] ?? 1.0);

    if (selectedCurrency == 'xof') {
      return '${convertedPrice.toStringAsFixed(0)} Fr';
    } else if (selectedCurrency == 'eur') {
      return '€${convertedPrice.toStringAsFixed(2)}';
    } else {
      return '\$${convertedPrice.toStringAsFixed(2)}';
    }
  }

  Future<void> fetchCryptoData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      // Récupérer les top 100 cryptomonnaies par capitalisation boursière
      final detailUrl =
          'https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=100&page=1&sparkline=false&locale=$selectedLanguage';
      final detailResponse = await http
          .get(Uri.parse(detailUrl))
          .timeout(const Duration(seconds: 30));

      if (detailResponse.statusCode == 200) {
        final List<dynamic> detailData = json.decode(detailResponse.body);
        setState(() {
          cryptos = detailData.asMap().entries.map((entry) {
            int index = entry.key;
            var crypto = entry.value;

            String marketCapStr = '';
            if (crypto['market_cap'] != null) {
              final marketCap = crypto['market_cap'] as num;
              if (marketCap >= 1000000000000) {
                marketCapStr =
                    '\$${(marketCap / 1000000000000).toStringAsFixed(2)}T';
              } else if (marketCap >= 1000000000) {
                marketCapStr =
                    '\$${(marketCap / 1000000000).toStringAsFixed(2)}B';
              } else if (marketCap >= 1000000) {
                marketCapStr = '\$${(marketCap / 1000000).toStringAsFixed(2)}M';
              } else {
                marketCapStr = '\$${marketCap.toStringAsFixed(2)}';
              }
            }

            final priceChange =
                (crypto['price_change_percentage_24h'] as num?)?.toDouble() ??
                0.0;

            return CryptoItem(
              id: crypto['id'] ?? '',
              rank: index + 1,
              name: crypto['name'] ?? 'Unknown',
              symbol: (crypto['symbol'] as String).toUpperCase(),
              price: (crypto['current_price'] as num?)?.toDouble() ?? 0.0,
              marketCap: marketCapStr,
              change: priceChange,
              iconColor: _getColorBySymbol(
                (crypto['symbol'] as String).toUpperCase(),
              ),
              isPositive: priceChange > 0,
            );
          }).toList();
          filteredCryptos = cryptos;
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          errorMessage =
              'Erreur: Impossible de charger les données (Code: ${detailResponse.statusCode})';
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        String errorMsg = 'Erreur de connexion';
        if (e.toString().contains('ClientException')) {
          errorMsg =
              'Impossible de se connecter à l\'API CoinGecko. Vérifiez votre connexion internet.';
        } else if (e.toString().contains('TimeoutException')) {
          errorMsg = 'La requête a expiré. Veuillez réessayer.';
        } else {
          errorMsg = 'Erreur: ${e.toString()}';
        }
        errorMessage = errorMsg;
      });
    }
  }

  Color _getColorBySymbol(String symbol) {
    final Map<String, Color> colorMap = {
      'BTC': Colors.orange,
      'ETH': Colors.grey,
      'USDT': Colors.teal,
      'XRP': Colors.blue,
      'BNB': Colors.yellow,
      'SOL': Colors.purple,
      'ADA': Colors.lightBlue,
      'DOGE': Colors.amber,
      'LINK': Colors.indigo,
      'DOT': Colors.pink,
    };
    return colorMap[symbol] ?? Colors.teal;
  }

  List<CryptoItem> get _displayCryptos {
    final base = filteredCryptos;
    if (showOnlyFavorites) {
      return base.where((c) => favorites.contains(c.id)).toList();
    }
    return base;
  }

  List<CryptoItem> get _greenCryptos {
    return _displayCryptos.where((c) => c.isPositive).toList();
  }

  List<CryptoItem> get _redCryptos {
    return _displayCryptos.where((c) => !c.isPositive).toList();
  }

  void _startAutoScrollCarousels() {
    const double greenStep = 0.8; // vitesse lente
    const double redStep = 1.2; // vitesse un peu plus rapide
    const duration = Duration(milliseconds: 40);

    _greenScrollTimer?.cancel();
    _redScrollTimer?.cancel();

    _greenScrollTimer = Timer.periodic(duration, (_) {
      if (!_greenScrollController.hasClients) return;
      final max = _greenScrollController.position.maxScrollExtent;
      final offset = _greenScrollController.offset + greenStep;
      if (max == 0) return;
      if (offset >= max) {
        _greenScrollController.jumpTo(0);
      } else {
        _greenScrollController.jumpTo(offset);
      }
    });

    _redScrollTimer = Timer.periodic(duration, (_) {
      if (!_redScrollController.hasClients) return;
      final max = _redScrollController.position.maxScrollExtent;
      if (max == 0) return;
      final offset = _redScrollController.offset - redStep;
      if (offset <= 0) {
        _redScrollController.jumpTo(max);
      } else {
        _redScrollController.jumpTo(offset);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text(
          'Crypto Tracker',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.language, color: Colors.white),
            tooltip: 'Langue',
            onSelected: (value) {
              _changeLanguage(value);
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem<String>(
                value: 'fr',
                child: Row(
                  children: [
                    if (selectedLanguage == 'fr')
                      const Icon(Icons.check, color: Colors.teal),
                    const SizedBox(width: 8),
                    const Text('Français'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'en',
                child: Row(
                  children: [
                    if (selectedLanguage == 'en')
                      const Icon(Icons.check, color: Colors.teal),
                    const SizedBox(width: 8),
                    const Text('English'),
                  ],
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () {
              if (globalStats != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GlobalStatsScreen(
                      globalStats: globalStats!,
                      toggleTheme: widget.toggleTheme,
                    ),
                  ),
                );
              }
            },
            tooltip: 'Statistiques Globales',
          ),
          IconButton(
            icon: const Icon(Icons.tips_and_updates),
            onPressed: () async {
              final isLoggedIn = await AuthService.isLoggedIn();
              if (isLoggedIn) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        AdviceScreen(toggleTheme: widget.toggleTheme),
                  ),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        LoginScreen(toggleTheme: widget.toggleTheme),
                  ),
                );
              }
            },
            tooltip: 'Conseils & Prédictions',
          ),
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => widget.toggleTheme(!isDark),
            tooltip: isDark ? 'Mode clair' : 'Mode sombre',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          isScrollable: true,
          tabs: const [Tab(text: 'Toutes')],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [Colors.grey[900]!, Colors.grey[800]!]
                : [Colors.teal[50]!, Colors.teal[100]!],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.teal,
                                width: 1.5,
                              ),
                            ),
                            child: DropdownButton<String>(
                              value: selectedCurrency,
                              onChanged: (String? newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    selectedCurrency = newValue;
                                  });
                                }
                              },
                              isExpanded: true,
                              underline: const SizedBox(),
                              items: currencyMap.entries.map((entry) {
                                return DropdownMenuItem<String>(
                                  value: entry.key,
                                  child: Text(
                                    entry.value,
                                    style: const TextStyle(
                                      color: Colors.teal,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 6,
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Rechercher une crypto...',
                              hintStyle: TextStyle(color: Colors.teal[400]),
                              prefixIcon: const Icon(
                                Icons.search,
                                color: Colors.teal,
                                size: 20,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Colors.teal,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                  color: Colors.teal[300]!,
                                  width: 1.5,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Colors.teal,
                                  width: 2,
                                ),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 0,
                              ),
                            ),
                            style: const TextStyle(
                              color: Colors.teal,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilterChip(
                        label: Text(
                          'Voir seulement mes favoris',
                          style: TextStyle(
                            color: showOnlyFavorites
                                ? Colors.white
                                : Colors.teal,
                          ),
                        ),
                        selected: showOnlyFavorites,
                        onSelected: (selected) {
                          setState(() {
                            showOnlyFavorites = selected;
                          });
                        },
                        selectedColor: Colors.teal,
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: Colors.teal),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: fetchCryptoData,
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      label: const Text(
                        'Actualiser',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_greenCryptos.isNotEmpty) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Monnaies en hausse',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 32,
                        child: Builder(
                          builder: (context) {
                            final greenList = _greenCryptos.take(15).toList();
                            return ListView.builder(
                              controller: _greenScrollController,
                              scrollDirection: Axis.horizontal,
                              itemCount: greenList.length,
                              itemBuilder: (context, index) {
                                final c = greenList[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              CryptoDetailScreen(
                                                crypto: c,
                                                formatPrice: _formatPrice,
                                              ),
                                        ),
                                      );
                                    },
                                    child: Chip(
                                      label: Text(
                                        '${c.symbol} (${c.change.toStringAsFixed(2)}%)',
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                      backgroundColor: Colors.green.withOpacity(
                                        0.1,
                                      ),
                                      side: const BorderSide(
                                        color: Colors.green,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (_redCryptos.isNotEmpty) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Monnaies en baisse',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.red[700],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 32,
                        child: Builder(
                          builder: (context) {
                            final redList = _redCryptos.take(15).toList();
                            return ListView.builder(
                              controller: _redScrollController,
                              scrollDirection: Axis.horizontal,
                              itemCount: redList.length,
                              itemBuilder: (context, index) {
                                final c = redList[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              CryptoDetailScreen(
                                                crypto: c,
                                                formatPrice: _formatPrice,
                                              ),
                                        ),
                                      );
                                    },
                                    child: Chip(
                                      label: Text(
                                        '${c.symbol} (${c.change.toStringAsFixed(2)}%)',
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                      backgroundColor: Colors.red.withOpacity(
                                        0.08,
                                      ),
                                      side: const BorderSide(color: Colors.red),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(child: _buildCryptoContent()),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Données fournies par CoinGecko API',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white70 : Colors.teal[600],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal,
        onPressed: () {
          _showInfoDialog(context);
        },
        child: const Icon(Icons.info, color: Colors.white),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[800]
            : Colors.teal[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.teal, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white70
                        : Colors.teal[700],
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCryptoContent() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
        ),
      );
    } else if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),
            const SizedBox(height: 10),
            Text(
              errorMessage!,
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    } else if (_displayCryptos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 60, color: Colors.teal),
            const SizedBox(height: 10),
            const Text(
              'Aucune cryptomonnaie trouvée',
              style: TextStyle(fontSize: 16, color: Colors.teal),
            ),
          ],
        ),
      );
    } else {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _displayCryptos.length,
        itemBuilder: (context, index) {
          return CryptoCardWithPrice(
            crypto: _displayCryptos[index],
            formatPrice: _formatPrice,
            isFavorite: favorites.contains(_displayCryptos[index].id),
            onFavoriteToggle: () => _toggleFavorite(_displayCryptos[index].id),
          );
        },
      );
    }
  }

  void _showInfoDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.teal[50]!, Colors.white],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.teal[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                DefaultTabController(
                  length: 3,
                  child: Column(
                    children: [
                      TabBar(
                        labelColor: Colors.teal,
                        unselectedLabelColor: Colors.teal[400],
                        indicatorColor: Colors.teal,
                        tabs: const [
                          Tab(text: 'À propos'),
                          Tab(text: 'FAQ'),
                          Tab(text: 'Éducation'),
                        ],
                      ),
                      SizedBox(
                        height: 400,
                        child: TabBarView(
                          children: [
                            SingleChildScrollView(
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'À propos de Crypto Tracker',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.teal,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Crypto Tracker est une application mobile conçue pour vous permettre de suivre en temps réel les prix des cryptomonnaies les plus populaires.',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.teal[800],
                                        height: 1.5,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    const Text(
                                      'Fonctionnalités:',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.teal,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    _buildFeatureItem('📊 Suivi en temps réel'),
                                    _buildFeatureItem(
                                      '🔄 Actualisation rapide',
                                    ),
                                    _buildFeatureItem('🔍 Recherche avancée'),
                                    _buildFeatureItem('💱 Multiple devises'),
                                    _buildFeatureItem(
                                      '📈 Variations en direct',
                                    ),
                                    const SizedBox(height: 16),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.teal[100],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'Version 1.0.0\n\nDonnées fournies par CoinGecko API',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.teal[900],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SingleChildScrollView(
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Questions Fréquemment Posées',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.teal,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    _buildFaqItem(
                                      'Comment les prix sont-ils actualisés?',
                                      'Les prix sont actualisés en temps réel via l\'API CoinGecko. Appuyez sur le bouton Actualiser.',
                                    ),
                                    _buildFaqItem(
                                      'Puis-je investir depuis l\'app?',
                                      'Non, Crypto Tracker est un outil de suivi uniquement.',
                                    ),
                                    _buildFaqItem(
                                      'L\'app est-elle gratuite?',
                                      'Oui, Crypto Tracker est entièrement gratuit et sans publicité.',
                                    ),
                                    _buildFaqItem(
                                      'Mes données sont-elles sécurisées?',
                                      'Nous ne stockons aucune donnée personnelle. L\'app fonctionne localement.',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SingleChildScrollView(
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Guide des Cryptomonnaies',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.teal,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    _buildEducationCard(
                                      'Qu\'est-ce qu\'une cryptomonnaie ?',
                                      'Une cryptomonnaie est une monnaie numérique décentralisée qui utilise la cryptographie pour sécuriser les transactions. Contrairement aux monnaies traditionnelles, elle n\'est pas contrôlée par une banque centrale.',
                                      Icons.currency_bitcoin,
                                    ),
                                    _buildEducationCard(
                                      'Qu\'est-ce qu\'une Coin ?',
                                      'Une "coin" est une cryptomonnaie qui fonctionne sur sa propre blockchain indépendante. Exemples : Bitcoin (BTC), Ethereum (ETH), Cardano (ADA). Chaque coin a son propre réseau et sa propre technologie.',
                                      Icons.circle,
                                    ),
                                    _buildEducationCard(
                                      'Qu\'est-ce qu\'un Token ?',
                                      'Un token est une cryptomonnaie qui fonctionne sur la blockchain d\'une autre cryptomonnaie. Exemples : USDT sur Ethereum, Wrapped Bitcoin. Les tokens utilisent l\'infrastructure existante.',
                                      Icons.token,
                                    ),
                                    _buildEducationCard(
                                      'Comment acheter des cryptomonnaies ?',
                                      'Vous pouvez acheter des cryptomonnaies sur des plateformes d\'échange (exchanges) comme Binance, Coinbase, ou Kraken. Créez un compte, vérifiez votre identité, et déposez des fonds pour commencer.',
                                      Icons.shopping_cart,
                                    ),
                                    _buildEducationCard(
                                      'Comment stocker ses cryptomonnaies ?',
                                      'Vous pouvez stocker vos cryptos dans un portefeuille numérique (wallet). Il existe des portefeuilles en ligne, sur mobile, ou matériels (hardware wallets) pour plus de sécurité.',
                                      Icons.account_balance_wallet,
                                    ),
                                    const SizedBox(height: 16),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.teal[100],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.warning_amber,
                                            color: Colors.orange,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              '⚠️ Investir dans les cryptomonnaies comporte des risques. Faites vos propres recherches avant d\'investir.',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.teal[900],
                                                fontStyle: FontStyle.italic,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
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
      },
    );
  }

  Widget _buildEducationCard(String title, String content, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.teal[200]!),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.teal, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(
              fontSize: 13,
              color: Colors.teal[700],
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        style: TextStyle(fontSize: 14, color: Colors.teal[700]),
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.teal[200]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            answer,
            style: TextStyle(
              fontSize: 13,
              color: Colors.teal[700],
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class CryptoCardWithPrice extends StatelessWidget {
  final CryptoItem crypto;
  final String Function(double) formatPrice;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;

  const CryptoCardWithPrice({
    super.key,
    required this.crypto,
    required this.formatPrice,
    this.isFavorite = false,
    this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                CryptoDetailScreen(crypto: crypto, formatPrice: formatPrice),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          border: Border.all(color: Colors.teal[200]!, width: 1),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.teal.withOpacity(0.1), blurRadius: 10),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 30,
                child: Text(
                  '#${crypto.rank}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal[400],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                radius: 22,
                backgroundColor: crypto.iconColor,
                child: Text(
                  crypto.symbol.isNotEmpty ? crypto.symbol[0] : '?',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      crypto.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      crypto.symbol,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.teal[500],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      formatPrice(crypto.price),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      crypto.marketCap,
                      style: TextStyle(fontSize: 11, color: Colors.teal[400]),
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: crypto.isPositive
                      ? Colors.green.withOpacity(0.15)
                      : Colors.red.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: crypto.isPositive
                        ? Colors.green.withOpacity(0.3)
                        : Colors.red.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  '${crypto.isPositive ? '↑' : '↓'} ${crypto.change.abs().toStringAsFixed(2)}%',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: crypto.isPositive
                        ? Colors.green[700]
                        : Colors.red[700],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : Colors.grey,
                  size: 20,
                ),
                onPressed: onFavoriteToggle ?? () {},
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
  Map<String, dynamic>? cryptoDetails;
  List<FlSpot> priceHistory = [];
  bool isLoading = true;
  String? errorMessage;
  String selectedPeriod = '1'; // 1 (24h), 7, 30, 365
  String selectedLanguage = 'fr';

  @override
  void initState() {
    super.initState();
    _loadLanguagePreference().then((_) {
      fetchCryptoDetails();
      fetchPriceHistory();
    });
  }

  Future<void> _loadLanguagePreference() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        selectedLanguage = prefs.getString('language') ?? 'fr';
      });
    }
  }

  Future<void> fetchCryptoDetails() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      // Charger la langue actuelle avant de faire l'appel
      final prefs = await SharedPreferences.getInstance();
      final lang = prefs.getString('language') ?? 'fr';

      final url =
          'https://api.coingecko.com/api/v3/coins/${widget.crypto.id}?localization=true&tickers=false&market_data=true&community_data=true&developer_data=false&sparkline=false';
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          cryptoDetails = data;
          selectedLanguage = lang;
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          errorMessage = 'Erreur: Impossible de charger les détails';
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Erreur: $e';
      });
    }
  }

  Future<void> fetchPriceHistory() async {
    try {
      setState(() {
        isLoading = true;
      });

      final url =
          'https://api.coingecko.com/api/v3/coins/${widget.crypto.id}/market_chart?vs_currency=usd&days=$selectedPeriod';
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final prices = data['prices'] as List;

        if (prices.isEmpty) {
          setState(() {
            priceHistory = [];
            isLoading = false;
          });
          return;
        }

        // Pour 365 jours, on utilise une agrégation différente pour réduire le nombre de points
        final maxPoints = selectedPeriod == '365' ? 100 : 50;
        final step = (prices.length / maxPoints).ceil();

        // Agrégation des données pour les périodes longues
        List<List<dynamic>> processedPrices = [];
        if (selectedPeriod == '365') {
          // Pour 365 jours, on prend la valeur moyenne par intervalle
          for (int i = 0; i < prices.length; i += step) {
            final end = i + step < prices.length ? i + step : prices.length;
            final chunk = prices.sublist(i, end);
            final avgPrice =
                chunk
                    .map((e) => (e[1] as num).toDouble())
                    .reduce((a, b) => a + b) /
                chunk.length;
            processedPrices.add([chunk[0][0], avgPrice]);
          }
        } else {
          // Pour les périodes plus courtes, on prend un échantillonnage
          for (int i = 0; i < prices.length; i += step) {
            processedPrices.add(prices[i]);
          }
          // S'assurer d'inclure le dernier point
          if (prices.isNotEmpty &&
              (processedPrices.isEmpty ||
                  processedPrices.last[0] != prices.last[0])) {
            processedPrices.add(prices.last);
          }
        }

        setState(() {
          priceHistory = processedPrices.asMap().entries.map((entry) {
            final priceData = entry.value;
            final price = (priceData[1] as num).toDouble();
            return FlSpot(entry.key.toDouble(), price);
          }).toList();
          isLoading = false;
        });
      } else {
        setState(() {
          priceHistory = [];
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        priceHistory = [];
        isLoading = false;
      });
      // On pourrait logger l'erreur ici pour le débogage
      debugPrint('Erreur lors du chargement des données: $e');
    }
  }

  String _formatLargeNumber(num? value) {
    if (value == null) return 'N/A';
    if (value >= 1000000000000) {
      return '\$${(value / 1000000000000).toStringAsFixed(2)}T';
    } else if (value >= 1000000000) {
      return '\$${(value / 1000000000).toStringAsFixed(2)}B';
    } else if (value >= 1000000) {
      return '\$${(value / 1000000).toStringAsFixed(2)}M';
    } else if (value >= 1000) {
      return '\$${(value / 1000).toStringAsFixed(2)}K';
    }
    return '\$${value.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal[50],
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
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
              ),
            )
          : errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.red),
                  const SizedBox(height: 10),
                  Text(
                    errorMessage!,
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: fetchCryptoDetails,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                    ),
                    child: const Text(
                      'Réessayer',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // En-tête avec logo et prix
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.teal.withOpacity(0.1),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: widget.crypto.iconColor,
                          child: Text(
                            widget.crypto.symbol.isNotEmpty
                                ? widget.crypto.symbol[0]
                                : '?',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.crypto.name,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.teal,
                                ),
                              ),
                              Text(
                                widget.crypto.symbol,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.teal[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              widget.formatPrice(widget.crypto.price),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.teal,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: widget.crypto.isPositive
                                    ? Colors.green.withOpacity(0.15)
                                    : Colors.red.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${widget.crypto.isPositive ? '↑' : '↓'} ${widget.crypto.change.abs().toStringAsFixed(2)}%',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: widget.crypto.isPositive
                                      ? Colors.green[700]
                                      : Colors.red[700],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Statistiques
                  if (cryptoDetails != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.teal.withOpacity(0.1),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Statistiques',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.teal,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildStatRow(
                            'Capitalisation boursière',
                            widget.crypto.marketCap,
                          ),
                          _buildStatRow(
                            'Volume 24h',
                            _formatLargeNumber(
                              cryptoDetails!['market_data']?['total_volume']?['usd'],
                            ),
                          ),
                          _buildStatRow(
                            'Offre en circulation',
                            _formatLargeNumber(
                              cryptoDetails!['market_data']?['circulating_supply'],
                            ),
                          ),
                          if (cryptoDetails!['market_data']?['total_supply'] !=
                              null)
                            _buildStatRow(
                              'Offre totale',
                              _formatLargeNumber(
                                cryptoDetails!['market_data']?['total_supply'],
                              ),
                            ),
                          _buildStatRow(
                            'Prix le plus haut 24h',
                            widget.formatPrice(
                              (cryptoDetails!['market_data']?['high_24h']?['usd']
                                          as num?)
                                      ?.toDouble() ??
                                  0.0,
                            ),
                          ),
                          _buildStatRow(
                            'Prix le plus bas 24h',
                            widget.formatPrice(
                              (cryptoDetails!['market_data']?['low_24h']?['usd']
                                          as num?)
                                      ?.toDouble() ??
                                  0.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Graphique historique
                    if (priceHistory.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.teal.withOpacity(0.1),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Évol. prix',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.teal,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                for (final period in ['1', '7', '30', '365'])
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      child: GestureDetector(
                                        onTap: () {
                                          if (selectedPeriod != period) {
                                            setState(() {
                                              selectedPeriod = period;
                                            });
                                            fetchPriceHistory();
                                          }
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: selectedPeriod == period
                                                ? Colors.teal
                                                : Colors.teal[50],
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            border: Border.all(
                                              color: Colors.teal,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            period == '1'
                                                ? '24h'
                                                : '${period}j',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: selectedPeriod == period
                                                  ? Colors.white
                                                  : Colors.teal,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 200,
                              child: LineChart(
                                LineChartData(
                                  gridData: FlGridData(show: false),
                                  titlesData: FlTitlesData(show: false),
                                  borderData: FlBorderData(show: false),
                                  minX: 0,
                                  maxX: priceHistory.length > 1
                                      ? priceHistory.length - 1.0
                                      : 1,
                                  minY: priceHistory.isEmpty
                                      ? 0
                                      : priceHistory
                                                .map((spot) => spot.y)
                                                .reduce(
                                                  (a, b) => a < b ? a : b,
                                                ) *
                                            0.95,
                                  maxY: priceHistory.isEmpty
                                      ? 100
                                      : priceHistory
                                                .map((spot) => spot.y)
                                                .reduce(
                                                  (a, b) => a > b ? a : b,
                                                ) *
                                            1.05,
                                  lineBarsData: [
                                    LineChartBarData(
                                      spots: priceHistory,
                                      isCurved: true,
                                      color: widget.crypto.isPositive
                                          ? Colors.green
                                          : Colors.red,
                                      barWidth: 2.5,
                                      isStrokeCapRound: true,
                                      dotData: const FlDotData(show: false),
                                      belowBarData: BarAreaData(
                                        show: true,
                                        color: widget.crypto.isPositive
                                            ? Colors.green.withOpacity(0.1)
                                            : Colors.red.withOpacity(0.1),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Boutons pour acheter et voir les plateformes
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              _showBuyDialog(context);
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: const BorderSide(
                                color: Colors.teal,
                                width: 1.5,
                              ),
                            ),
                            icon: const Icon(
                              Icons.shopping_bag,
                              color: Colors.teal,
                              size: 18,
                            ),
                            label: const Text(
                              'Acheter',
                              style: TextStyle(
                                color: Colors.teal,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ExchangesScreen(
                                    cryptoId: widget.crypto.id,
                                    cryptoName: widget.crypto.name,
                                    cryptoSymbol: widget.crypto.symbol,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(
                              Icons.store,
                              color: Colors.white,
                              size: 18,
                            ),
                            label: const Text(
                              'Plateformes',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Description
                    if (cryptoDetails!['description'] != null &&
                        (cryptoDetails!['description'] is Map) &&
                        (cryptoDetails!['description'] as Map).isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.teal.withOpacity(0.1),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Description',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.teal,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _cleanDescription(
                                _getDescription(
                                  cryptoDetails!['description'],
                                  selectedLanguage,
                                ),
                              ),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.teal[800],
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 14, color: Colors.teal[700])),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          ),
        ],
      ),
    );
  }

  String _getDescription(dynamic descriptionData, String lang) {
    if (descriptionData == null || descriptionData is! Map) {
      return 'Aucune description disponible';
    }

    final descriptionMap = descriptionData as Map<String, dynamic>;

    // Essayer la langue sélectionnée
    if (descriptionMap[lang] != null &&
        descriptionMap[lang].toString().trim().isNotEmpty) {
      return descriptionMap[lang].toString();
    }

    // Essayer anglais
    if (descriptionMap['en'] != null &&
        descriptionMap['en'].toString().trim().isNotEmpty) {
      return descriptionMap['en'].toString();
    }

    // Essayer français
    if (descriptionMap['fr'] != null &&
        descriptionMap['fr'].toString().trim().isNotEmpty) {
      return descriptionMap['fr'].toString();
    }

    // Essayer n'importe quelle langue disponible
    for (var value in descriptionMap.values) {
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }

    return 'Aucune description disponible';
  }

  String _cleanDescription(String description) {
    if (description.isEmpty || description == 'Aucune description disponible') {
      return description;
    }
    // Nettoyer le HTML de la description
    return description
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll(RegExp(r'\n+'), '\n')
        .trim();
  }

  void _showBuyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.teal),
            const SizedBox(width: 8),
            Text(
              'Acheter ${widget.crypto.name}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pour acheter cette cryptomonnaie, vous pouvez :',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 12),
            _buildBuyOption(
              'Voir les plateformes',
              'Consultez toutes les plateformes d\'échange disponibles',
              Icons.store,
              () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ExchangesScreen(
                      cryptoId: widget.crypto.id,
                      cryptoName: widget.crypto.name,
                      cryptoSymbol: widget.crypto.symbol,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            _buildBuyOption(
              'En savoir plus',
              'Découvrez ce qu\'est une cryptomonnaie',
              Icons.school,
              () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EducationScreen(),
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildBuyOption(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.teal[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.teal[200]!),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.teal, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.teal[700]),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.teal),
          ],
        ),
      ),
    );
  }
}

class ExchangesScreen extends StatefulWidget {
  final String cryptoId;
  final String cryptoName;
  final String cryptoSymbol;
  final bool isGlobal;

  const ExchangesScreen({
    super.key,
    required this.cryptoId,
    required this.cryptoName,
    required this.cryptoSymbol,
    this.isGlobal = false,
  });

  @override
  State<ExchangesScreen> createState() => _ExchangesScreenState();
}

class _ExchangesScreenState extends State<ExchangesScreen> {
  List<dynamic> exchanges = [];
  bool isLoading = true;
  String? errorMessage;
  String sortBy = 'volume'; // volume, trust_score, name

  @override
  void initState() {
    super.initState();
    fetchExchanges();
  }

  Future<void> fetchExchanges() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      String url;
      if (widget.isGlobal) {
        // Récupérer toutes les plateformes d'échange
        url = 'https://api.coingecko.com/api/v3/exchanges?per_page=100&page=1';
      } else {
        // Récupérer les tickers (échanges) pour cette crypto
        url =
            'https://api.coingecko.com/api/v3/coins/${widget.cryptoId}/tickers?include_exchange_logo=true&page=1';
      }

      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          if (widget.isGlobal) {
            // Format pour l'API globale des exchanges
            exchanges = (data as List)
                .map(
                  (exchange) => <String, dynamic>{
                    'market': <String, dynamic>{
                      'name': exchange['name'] ?? 'Unknown',
                      'logo': exchange['image'] ?? '',
                    },
                    'volume': exchange['trade_volume_24h_btc'] ?? 0,
                    'trust_score': exchange['trust_score'] ?? '',
                    'base': '',
                    'target': '',
                    'last': 0,
                    'trade_url': exchange['url'] ?? '',
                  },
                )
                .toList();
          } else {
            // Format pour les tickers d'une crypto
            exchanges = data['tickers'] ?? [];
          }
          _sortExchanges();
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          errorMessage =
              'Erreur: Impossible de charger les plateformes (Code: ${response.statusCode})';
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Erreur: $e';
      });
    }
  }

  void _sortExchanges() {
    switch (sortBy) {
      case 'volume':
        exchanges.sort((a, b) {
          final volA = (a['volume'] as num?)?.toDouble() ?? 0.0;
          final volB = (b['volume'] as num?)?.toDouble() ?? 0.0;
          return volB.compareTo(volA);
        });
        break;
      case 'trust_score':
        exchanges.sort((a, b) {
          final scoreA = _getTrustScoreValue(a['trust_score']);
          final scoreB = _getTrustScoreValue(b['trust_score']);
          return scoreB.compareTo(scoreA);
        });
        break;
      case 'name':
        exchanges.sort((a, b) {
          final nameA = (a['market']?['name'] ?? '').toString();
          final nameB = (b['market']?['name'] ?? '').toString();
          return nameA.compareTo(nameB);
        });
        break;
    }
  }

  int _getTrustScoreValue(String? score) {
    switch (score?.toLowerCase()) {
      case 'green':
        return 3;
      case 'yellow':
        return 2;
      case 'red':
        return 1;
      default:
        return 0;
    }
  }

  Color _getTrustScoreColor(String? score) {
    switch (score?.toLowerCase()) {
      case 'green':
        return Colors.green;
      case 'yellow':
        return Colors.orange;
      case 'red':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatVolume(num? volume) {
    if (volume == null) return 'N/A';
    if (widget.isGlobal) {
      // Volume en BTC pour l'API globale
      if (volume >= 1000000) {
        return '${(volume / 1000000).toStringAsFixed(2)}M BTC';
      } else if (volume >= 1000) {
        return '${(volume / 1000).toStringAsFixed(2)}K BTC';
      }
      return '${volume.toStringAsFixed(2)} BTC';
    } else {
      // Volume en USD pour les tickers
      if (volume >= 1000000000) {
        return '\$${(volume / 1000000000).toStringAsFixed(2)}B';
      } else if (volume >= 1000000) {
        return '\$${(volume / 1000000).toStringAsFixed(2)}M';
      } else if (volume >= 1000) {
        return '\$${(volume / 1000).toStringAsFixed(2)}K';
      }
      return '\$${volume.toStringAsFixed(2)}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal[50],
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: widget.isGlobal
            ? const Text(
                'Plateformes d\'échange',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Plateformes d\'échange',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    '${widget.cryptoName} (${widget.cryptoSymbol})',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
        iconTheme: const IconThemeData(color: Colors.white),
        automaticallyImplyLeading: !widget.isGlobal,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Text(
                  'Trier par: ',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButton<String>(
                      value: sortBy,
                      isExpanded: true,
                      underline: const SizedBox(),
                      items: const [
                        DropdownMenuItem(
                          value: 'volume',
                          child: Text('Volume'),
                        ),
                        DropdownMenuItem(
                          value: 'trust_score',
                          child: Text('Score de confiance'),
                        ),
                        DropdownMenuItem(value: 'name', child: Text('Nom')),
                      ],
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            sortBy = newValue;
                            _sortExchanges();
                          });
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
              ),
            )
          : errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.red),
                  const SizedBox(height: 10),
                  Text(
                    errorMessage!,
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: fetchExchanges,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                    ),
                    child: const Text(
                      'Réessayer',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            )
          : exchanges.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.swap_horiz, size: 60, color: Colors.teal),
                  const SizedBox(height: 10),
                  const Text(
                    'Aucune plateforme disponible',
                    style: TextStyle(fontSize: 16, color: Colors.teal),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: fetchExchanges,
              color: Colors.teal,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: exchanges.length,
                itemBuilder: (context, index) {
                  final exchange = exchanges[index];
                  final market = exchange['market'] ?? {};
                  final exchangeName = market['name'] ?? 'Inconnu';
                  final exchangeLogo = market['logo'] ?? '';
                  final base = exchange['base'] ?? '';
                  final target = exchange['target'] ?? '';
                  final volume = exchange['volume'] ?? 0;
                  final trustScore = exchange['trust_score'] ?? '';
                  final lastPrice = exchange['last'] ?? 0;
                  final tradeUrl = exchange['trade_url'] ?? '';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.teal.withOpacity(0.1),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: InkWell(
                      onTap: tradeUrl.isNotEmpty
                          ? () {
                              // Optionnel: ouvrir le lien dans le navigateur
                              // url_launcher package serait nécessaire
                            }
                          : null,
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            // Logo de l'échange
                            if (exchangeLogo.isNotEmpty)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  exchangeLogo,
                                  width: 50,
                                  height: 50,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          color: Colors.teal[100],
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.swap_horiz,
                                          color: Colors.teal,
                                        ),
                                      ),
                                ),
                              )
                            else
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Colors.teal[100],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.swap_horiz,
                                  color: Colors.teal,
                                ),
                              ),
                            const SizedBox(width: 16),
                            // Informations
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    exchangeName,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.teal,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  if (base.isNotEmpty && target.isNotEmpty)
                                    Text(
                                      '$base / $target',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.teal[600],
                                      ),
                                    )
                                  else if (widget.isGlobal)
                                    Text(
                                      'Volume 24h',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.teal[600],
                                      ),
                                    ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.attach_money,
                                        size: 14,
                                        color: Colors.teal[600],
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        _formatVolume(volume),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.teal[700],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Score de confiance et prix
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (trustScore.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getTrustScoreColor(
                                        trustScore,
                                      ).withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: _getTrustScoreColor(trustScore),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.verified,
                                          size: 12,
                                          color: _getTrustScoreColor(
                                            trustScore,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          trustScore.toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: _getTrustScoreColor(
                                              trustScore,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                const SizedBox(height: 8),
                                Text(
                                  '\$${(lastPrice as num?)?.toStringAsFixed(2) ?? 'N/A'}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.teal,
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
}
