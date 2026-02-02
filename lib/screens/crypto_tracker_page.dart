import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/crypto_item.dart';
import '../widgets/crypto_card.dart';
import 'education_screen.dart';
import 'global_stats_screen.dart';
import 'advice_screen.dart';
import 'crypto_detail_screen.dart';
import 'favorites_screen.dart';
import 'investment_simulator_screen.dart';
import 'backtesting_screen.dart';
import 'trend_analysis_screen.dart';
import 'crypto_scanner_screen.dart';
import 'ai_predictions_screen.dart';
import 'security_alerts_screen.dart';
import 'advanced_courses_screen.dart';
import 'auth/login_screen.dart';
import 'profile_screen.dart';
import '../services/auth_service.dart';
import '../services/cache_service.dart';
import '../services/crypto_category_service.dart';

class CryptoTrackerApp extends StatelessWidget {
  final Function(bool) toggleTheme;

  const CryptoTrackerApp({super.key, required this.toggleTheme});

  @override
  Widget build(BuildContext context) {
    return CryptoTrackerPage(toggleTheme: toggleTheme);
  }
}

class CryptoTrackerPage extends StatefulWidget {
  final Function(bool) toggleTheme;

  const CryptoTrackerPage({super.key, required this.toggleTheme});

  @override
  State<CryptoTrackerPage> createState() => _CryptoTrackerPageState();
}

class _CryptoTrackerPageState extends State<CryptoTrackerPage> {
  List<CryptoItem> _cryptos = [];
  List<CryptoItem> _filteredCryptos = [];
  List<String> _favorites = [];
  bool _isLoading = true;
  String _searchQuery = '';
  final String _selectedCurrency = 'usd';
  String _priceFilter = 'all'; // 'all', 'gainers', 'losers'
  CryptoCategory _selectedCategory = CryptoCategory.all;
  Map<String, dynamic> _globalStats = {};
  final Random _random = Random();
  final ScrollController _gainersScrollController = ScrollController();
  final ScrollController _losersScrollController = ScrollController();
  final ScrollController _mainScrollController = ScrollController();
  Timer? _gainersTimer;
  Timer? _losersTimer;
  Timer? _priceRefreshTimer;
  bool _isGainersScrolling = false;
  bool _isLosersScrolling = false;
  
  // Pagination
  int _currentPage = 1;
  bool _isLoadingMore = false;
  bool _hasMoreData = true;
  static const int _perPage = 50; // Nombre de cryptos par page (réduit pour améliorer les performances sur mobile)

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    _loadCachedData(); // Charger les données en cache d'abord
    _fetchData(); // Mettre à jour en arrière-plan
    _setupScrollListeners();
    _setupMainScrollListener(); // Écouter le scroll de la liste principale
    // Initialiser le scroll des losers à la fin après le premier build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_losersScrollController.hasClients) {
        _losersScrollController.jumpTo(_losersScrollController.position.maxScrollExtent);
      }
    });
    _startAutoScroll();
    _startPriceRefresh(); // Démarrer le rafraîchissement automatique des prix
  }

  void _startPriceRefresh() {
    // Rafraîchir les prix toutes les 60 secondes (seulement la première page) - réduit pour économiser la batterie et la bande passante
    _priceRefreshTimer = Timer.periodic(const Duration(seconds: 60), (timer) {
      if (mounted && !_isLoading) {
        _fetchCryptos(page: 1, isRefresh: false);
        _fetchGlobalStats();
      }
    });
  }

  Future<void> _loadCachedData() async {
    // Charger les cryptos depuis le cache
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
          iconColor: _generateColor(json['id']),
          isPositive: change >= 0,
          imageUrl: json['image'] as String?,
        );
      }).toList();

      if (mounted) {
        setState(() {
          _cryptos = cryptos;
          _isLoading = false; // Afficher les données immédiatement
        });
        _applyFilters();
      }
    }

    // Charger les stats globales depuis le cache
    final cachedStats = await CacheService.loadGlobalStats();
    if (cachedStats != null && mounted) {
      setState(() {
        _globalStats = cachedStats['data'] ?? {};
      });
    }
  }

  void _setupScrollListeners() {
    _gainersScrollController.addListener(() {
      if (_gainersScrollController.hasClients) {
        _isGainersScrolling = _gainersScrollController.position.isScrollingNotifier.value;
      }
    });
    _losersScrollController.addListener(() {
      if (_losersScrollController.hasClients) {
        _isLosersScrolling = _losersScrollController.position.isScrollingNotifier.value;
      }
    });
  }

  void _setupMainScrollListener() {
    _mainScrollController.addListener(() {
      if (!_mainScrollController.hasClients) return;
      
      // Détecter quand on arrive près du bas (80% de la liste)
      final maxScroll = _mainScrollController.position.maxScrollExtent;
      final currentScroll = _mainScrollController.position.pixels;
      final threshold = maxScroll * 0.8;

      // Charger plus de données si on est proche du bas et qu'il y a encore des données
      if (currentScroll >= threshold && 
          !_isLoadingMore && 
          _hasMoreData && 
          !_isLoading) {
        _loadMoreCryptos();
      }
    });
  }

  @override
  void dispose() {
    _gainersScrollController.dispose();
    _losersScrollController.dispose();
    _mainScrollController.dispose();
    _gainersTimer?.cancel();
    _losersTimer?.cancel();
    _priceRefreshTimer?.cancel();
    super.dispose();
  }

  void _startAutoScroll() {
    // Défilement automatique pour les gainers
    _gainersTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (_gainersScrollController.hasClients && !_isGainersScrolling) {
        final maxScroll = _gainersScrollController.position.maxScrollExtent;
        final currentScroll = _gainersScrollController.position.pixels;
        
        if (maxScroll > 0) {
          if (currentScroll >= maxScroll - 1) {
            // Retour au début de manière instantanée pour un défilement infini
            _gainersScrollController.jumpTo(0);
          } else {
            // Défilement progressif
            _gainersScrollController.jumpTo(currentScroll + 0.5);
          }
        }
      }
    });

    // Défilement automatique pour les losers (sens inverse)
    _losersTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (_losersScrollController.hasClients && !_isLosersScrolling) {
        final maxScroll = _losersScrollController.position.maxScrollExtent;
        final currentScroll = _losersScrollController.position.pixels;
        
        if (maxScroll > 0) {
          if (currentScroll <= 1) {
            // Retour à la fin de manière instantanée pour un défilement infini
            _losersScrollController.jumpTo(maxScroll);
          } else {
            // Défilement progressif en sens inverse (de droite à gauche)
            _losersScrollController.jumpTo(currentScroll - 0.5);
          }
        }
      }
    });
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _favorites = prefs.getStringList('favorites') ?? [];
    });
  }

  Future<void> _fetchData() async {
    if (!mounted) return;
    
    // Ne pas afficher le loader si on a déjà des données en cache
    final hasCache = await CacheService.isCryptosCacheValid();
    if (!hasCache && mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      await Future.wait([
        _fetchCryptos(),
        _fetchGlobalStats(),
      ]);
    } catch (e) {
      if (mounted) {
        // Ne pas afficher d'erreur si on a des données en cache
        if (!hasCache) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur de chargement: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _fetchCryptos({int page = 1, bool isRefresh = false}) async {
    if (isRefresh) {
      setState(() {
        _currentPage = 1;
        _hasMoreData = true;
        _cryptos.clear();
      });
    }

    try {
      final response = await http.get(
        Uri.parse(
          'https://api.coingecko.com/api/v3/coins/markets?vs_currency=$_selectedCurrency&order=market_cap_desc&per_page=$_perPage&page=$page&sparkline=false',
        ),
      ).timeout(const Duration(seconds: 30)); // Timeout augmenté pour les connexions mobiles lentes

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        
        // Si on reçoit moins de cryptos que demandé, il n'y a plus de données
        if (data.length < _perPage) {
          _hasMoreData = false;
        }

        // Sauvegarder en cache seulement pour la première page
        if (page == 1) {
          await CacheService.saveCryptos(data);
        }
        
        final List<CryptoItem> newCryptos = data.map((json) {
          final change = (json['price_change_percentage_24h'] ?? 0.0).toDouble();
          return CryptoItem(
            id: json['id'],
            rank: json['market_cap_rank'] ?? 0,
            name: json['name'],
            symbol: json['symbol'].toUpperCase(),
            price: (json['current_price'] ?? 0.0).toDouble(),
            marketCap: _formatMarketCap(json['market_cap'] ?? 0),
            change: change,
            iconColor: _generateColor(json['id']),
            isPositive: change >= 0,
            imageUrl: json['image'] as String?,
          );
        }).toList();

        if (mounted) {
          setState(() {
            if (page == 1) {
              _cryptos = newCryptos;
            } else {
              // Ajouter les nouvelles cryptos à la liste existante
              _cryptos.addAll(newCryptos);
            }
            _currentPage = page;
          });
          _applyFilters();
        }
      }
    } catch (e) {
      if (mounted) {
        if (page == 1) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Erreur de connexion. Vérifiez votre internet.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    }
  }

  Future<void> _loadMoreCryptos() async {
    if (_isLoadingMore || !_hasMoreData) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      await _fetchCryptos(page: _currentPage + 1);
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    }
  }

  Future<void> _fetchGlobalStats() async {
    try {
      final response = await http.get(
        Uri.parse('https://api.coingecko.com/api/v3/global'),
      ).timeout(const Duration(seconds: 30)); // Timeout augmenté pour les connexions mobiles lentes

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Sauvegarder en cache
        await CacheService.saveGlobalStats(data);
        
        if (mounted) {
          setState(() {
            _globalStats = data['data'] ?? {};
          });
        }
      }
    } catch (e) {
      // Ignorer les erreurs de stats globales
    }
  }

  Color _generateColor(String id) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
      Colors.cyan,
      Colors.amber,
    ];
    return colors[_random.nextInt(colors.length)];
  }

  String _formatMarketCap(double marketCap) {
    if (marketCap >= 1000000000000) {
      return '\$${(marketCap / 1000000000000).toStringAsFixed(2)}T';
    } else if (marketCap >= 1000000000) {
      return '\$${(marketCap / 1000000000).toStringAsFixed(2)}B';
    } else if (marketCap >= 1000000) {
      return '\$${(marketCap / 1000000).toStringAsFixed(2)}M';
    }
    return '\$${marketCap.toStringAsFixed(2)}';
  }

  String _formatPrice(double price) {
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

  void _filterCryptos(String query) {
    setState(() {
      _searchQuery = query;
      _applyFilters();
    });
  }

  void _applyFilters() {
    List<CryptoItem> filtered = List.from(_cryptos);

    // Appliquer le filtre de catégorie
    if (_selectedCategory != CryptoCategory.all) {
      filtered = CryptoCategoryService.filterByCategory(filtered, _selectedCategory);
    }

    // Appliquer le filtre de recherche
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((crypto) {
        return crypto.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            crypto.symbol.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // Appliquer le filtre hausse/baisse
    if (_priceFilter == 'gainers') {
      filtered = filtered.where((crypto) => crypto.isPositive).toList();
    } else if (_priceFilter == 'losers') {
      filtered = filtered.where((crypto) => !crypto.isPositive).toList();
    }

    setState(() {
      _filteredCryptos = filtered;
    });
  }

  void _setPriceFilter(String filter) {
    setState(() {
      _priceFilter = filter;
      _applyFilters();
    });
  }

  void _setCategoryFilter(CryptoCategory category) {
    setState(() {
      _selectedCategory = category;
      _applyFilters();
    });
  }

  Future<void> _toggleFavorite(String cryptoId) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_favorites.contains(cryptoId)) {
        _favorites.remove(cryptoId);
      } else {
        _favorites.add(cryptoId);
      }
    });
    await prefs.setStringList('favorites', _favorites);
  }

  List<CryptoItem> _getTopGainers() {
    final gainers = _cryptos.where((c) => c.isPositive).toList()
      ..sort((a, b) => b.change.compareTo(a.change));
    return gainers.take(5).toList();
  }

  List<CryptoItem> _getTopLosers() {
    final losers = _cryptos.where((c) => !c.isPositive).toList()
      ..sort((a, b) => a.change.compareTo(b.change));
    return losers.take(5).toList();
  }

  Widget _buildDrawer(bool isDark) {
    return Drawer(
      backgroundColor: isDark ? Colors.grey[900] : Colors.white,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.teal,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.account_circle,
                  size: 64,
                  color: Colors.white,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Menu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Mon Profil'),
            onTap: () async {
              Navigator.pop(context);
              final isLoggedIn = await AuthService.isLoggedIn();
              if (isLoggedIn) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfileScreen(toggleTheme: widget.toggleTheme),
                  ),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LoginScreen(toggleTheme: widget.toggleTheme),
                  ),
                );
              }
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text('Mes Favoris'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FavoritesScreen(
                    formatPrice: _formatPrice,
                    toggleTheme: widget.toggleTheme,
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.security),
            title: const Text('Alertes de Sécurité'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SecurityAlertsScreen(
                    formatPrice: _formatPrice,
                    toggleTheme: widget.toggleTheme,
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.search),
            title: const Text('Scanner de Cryptos'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CryptoScannerScreen(
                    formatPrice: _formatPrice,
                    toggleTheme: widget.toggleTheme,
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.psychology),
            title: const Text('Prédictions IA'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AIPredictionsScreen(
                    formatPrice: _formatPrice,
                    toggleTheme: widget.toggleTheme,
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.trending_up),
            title: const Text('Analyse de Tendances'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TrendAnalysisScreen(
                    formatPrice: _formatPrice,
                    toggleTheme: widget.toggleTheme,
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.analytics),
            title: const Text('Statistiques Globales'),
            onTap: () {
              Navigator.pop(context);
              if (_globalStats.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GlobalStatsScreen(
                      globalStats: _globalStats,
                      toggleTheme: widget.toggleTheme,
                    ),
                  ),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.school),
            title: const Text('Cours Avancés'),
            subtitle: const Text('Connexion requise', style: TextStyle(fontSize: 12)),
            onTap: () async {
              Navigator.pop(context);
              final isLoggedIn = await AuthService.isLoggedIn();
              if (isLoggedIn) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdvancedCoursesScreen(
                      toggleTheme: widget.toggleTheme,
                    ),
                  ),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LoginScreen(toggleTheme: widget.toggleTheme),
                  ),
                );
              }
            },
          ),
          const Divider(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.teal[50],
      drawer: _buildDrawer(isDark),
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text(
          'Crypto Tracker',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              _showCategoryFilterDialog(context, isDark);
            },
            tooltip: 'Filtres par catégorie',
          ),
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
                // Barre de recherche
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    onChanged: _filterCryptos,
                    decoration: InputDecoration(
                      hintText: 'Rechercher une cryptomonnaie...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: isDark ? Colors.grey[800] : Colors.white,
                    ),
                  ),
                ),
                // Filtres hausse/baisse
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildFilterChip(
                          'Toutes',
                          'all',
                          Icons.list,
                          isDark,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildFilterChip(
                          'En hausse',
                          'gainers',
                          Icons.trending_up,
                          isDark,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildFilterChip(
                          'En baisse',
                          'losers',
                          Icons.trending_down,
                          isDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Sections hausse/baisse
                if (_cryptos.isNotEmpty) ...[
                  _buildTrendSection('En hausse', _getTopGainers(), true, _gainersScrollController),
                  _buildTrendSection('En baisse', _getTopLosers(), false, _losersScrollController),
                ],
                // Liste des cryptos
                Expanded(
                  child: _filteredCryptos.isEmpty
                      ? Center(
                          child: Text(
                            _searchQuery.isEmpty
                                ? 'Chargement...'
                                : 'Aucune cryptomonnaie trouvée',
                            style: TextStyle(
                              color: isDark ? Colors.white70 : Colors.teal[700],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchData,
                          color: Colors.teal,
                          child: ListView.builder(
                            controller: _mainScrollController,
                            padding: const EdgeInsets.all(16),
                            itemCount: _filteredCryptos.length + (_isLoadingMore ? 1 : 0),
                            itemBuilder: (context, index) {
                              // Afficher l'indicateur de chargement en bas
                              if (index == _filteredCryptos.length) {
                                return const Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
                                    ),
                                  ),
                                );
                              }

                              final crypto = _filteredCryptos[index];
                              return CryptoCardWithPrice(
                                crypto: crypto,
                                formatPrice: _formatPrice,
                                isFavorite: _favorites.contains(crypto.id),
                                onFavoriteToggle: () => _toggleFavorite(crypto.id),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'backtesting',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BacktestingScreen(
                    formatPrice: _formatPrice,
                    toggleTheme: widget.toggleTheme,
                  ),
                ),
              );
            },
            backgroundColor: Colors.indigo,
            tooltip: 'Backtesting de stratégies',
            child: const Icon(Icons.analytics, color: Colors.white),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'simulator',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => InvestmentSimulatorScreen(
                    formatPrice: _formatPrice,
                    toggleTheme: widget.toggleTheme,
                  ),
                ),
              );
            },
            backgroundColor: Colors.purple,
            tooltip: 'Simulateur d\'investissement',
            child: const Icon(Icons.calculate, color: Colors.white),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'education',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EducationScreen(toggleTheme: widget.toggleTheme),
                ),
              );
            },
            backgroundColor: Colors.teal,
            tooltip: 'Éducation',
            child: const Icon(Icons.school, color: Colors.white),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'advice',
            onPressed: () async {
              final isLoggedIn = await AuthService.isLoggedIn();
              if (!mounted) return;
              if (isLoggedIn) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdviceScreen(toggleTheme: widget.toggleTheme),
                  ),
                );
              } else {
                if (!mounted) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LoginScreen(toggleTheme: widget.toggleTheme),
                  ),
                );
              }
            },
            backgroundColor: Colors.orange,
            tooltip: 'Prédictions (Connexion requise)',
            child: const Icon(Icons.trending_up, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String filter, IconData icon, bool isDark) {
    final isSelected = _priceFilter == filter;
    final isGainers = filter == 'gainers';
    final isLosers = filter == 'losers';
    
    Color backgroundColor;
    Color textColor;
    
    if (isSelected) {
      if (isGainers) {
        backgroundColor = Colors.green;
        textColor = Colors.white;
      } else if (isLosers) {
        backgroundColor = Colors.red;
        textColor = Colors.white;
      } else {
        backgroundColor = Colors.teal;
        textColor = Colors.white;
      }
    } else {
      backgroundColor = isDark ? Colors.grey[800]! : Colors.grey[200]!;
      textColor = isDark ? Colors.white70 : Colors.black87;
    }

    return InkWell(
      onTap: () => _setPriceFilter(filter),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? (isGainers ? Colors.green[700]! : isLosers ? Colors.red[700]! : Colors.teal[700]!)
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: textColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(CryptoCategory category, bool isDark) {
    final isSelected = _selectedCategory == category;
    
    return FilterChip(
      selected: isSelected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icône PNG avec fond transparent
          Image.asset(
            category.iconPath,
            width: 16,
            height: 16,
            errorBuilder: (context, error, stackTrace) {
              // Fallback vers une icône Material si l'image n'existe pas
              return Icon(
                Icons.category,
                size: 16,
                color: isSelected 
                    ? Colors.white 
                    : (isDark ? Colors.white70 : Colors.black87),
              );
            },
          ),
          const SizedBox(width: 4),
          Text(category.label),
        ],
      ),
      onSelected: (selected) {
        _setCategoryFilter(selected ? category : CryptoCategory.all);
      },
      selectedColor: Colors.teal,
      checkmarkColor: Colors.white,
      backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
      labelStyle: TextStyle(
        color: isSelected 
            ? Colors.white 
            : (isDark ? Colors.white70 : Colors.black87),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  void _showCategoryFilterDialog(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? Colors.grey[900] : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filtres par catégorie',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: CryptoCategoryService.getAllCategories().map((category) {
                  return _buildCategoryChip(category, isDark);
                }).toList(),
              ),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Fermer'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTrendSection(String title, List<CryptoItem> cryptos, bool isPositive, ScrollController scrollController) {
    if (cryptos.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isPositive ? Colors.green[700] : Colors.red[700],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 50,
            child: ListView.builder(
              controller: scrollController,
              scrollDirection: Axis.horizontal,
              reverse: !isPositive, // Défilement inverse pour les losers
              itemCount: cryptos.length * 2, // Dupliquer pour un défilement infini
              itemBuilder: (context, index) {
                final crypto = cryptos[index % cryptos.length];
                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CryptoDetailScreen(
                          crypto: crypto,
                          formatPrice: _formatPrice,
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isPositive
                          ? Colors.green.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isPositive
                            ? Colors.green.withOpacity(0.3)
                            : Colors.red.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          crypto.symbol,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isPositive ? Colors.green[700] : Colors.red[700],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${crypto.isPositive ? '+' : ''}${crypto.change.toStringAsFixed(2)}%',
                          style: TextStyle(
                            fontSize: 10,
                            color: isPositive ? Colors.green[700] : Colors.red[700],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
