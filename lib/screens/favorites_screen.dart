import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/crypto_item.dart';
import '../widgets/crypto_card.dart';
import 'crypto_detail_screen.dart';
import '../services/cache_service.dart';

class FavoritesScreen extends StatefulWidget {
  final String Function(double) formatPrice;
  final Function(bool) toggleTheme;

  const FavoritesScreen({
    super.key,
    required this.formatPrice,
    required this.toggleTheme,
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<CryptoItem> _favoriteCryptos = [];
  List<String> _favorites = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    _loadFavoriteCryptos();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _favorites = prefs.getStringList('favorites') ?? [];
    });
  }

  Future<void> _loadFavoriteCryptos() async {
    setState(() {
      _isLoading = true;
    });

    // Charger depuis le cache d'abord
    final cachedCryptos = await CacheService.loadCryptos();
    if (cachedCryptos != null && cachedCryptos.isNotEmpty) {
      _updateFavoriteCryptos(cachedCryptos);
    }

    // Mettre à jour depuis l'API
    try {
      final response = await http.get(
        Uri.parse(
          'https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=100&page=1&sparkline=false',
        ),
      ).timeout(const Duration(seconds: 30)); // Timeout augmenté pour les connexions mobiles lentes

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        await CacheService.saveCryptos(data);
        _updateFavoriteCryptos(data);
      }
    } catch (e) {
      print('Erreur lors du chargement des favoris: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _updateFavoriteCryptos(List<dynamic> cryptosData) {
    final List<CryptoItem> favoriteCryptos = [];
    
    for (var json in cryptosData) {
      if (_favorites.contains(json['id'])) {
        final change = (json['price_change_percentage_24h'] ?? 0.0).toDouble();
        favoriteCryptos.add(CryptoItem(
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
        ));
      }
    }

    // Trier par rang
    favoriteCryptos.sort((a, b) => a.rank.compareTo(b.rank));

    if (mounted) {
      setState(() {
        _favoriteCryptos = favoriteCryptos;
      });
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
      Colors.indigo,
      Colors.pink,
    ];
    return colors[id.hashCode % colors.length];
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

  Future<void> _toggleFavorite(String cryptoId) async {
    final prefs = await SharedPreferences.getInstance();
    if (_favorites.contains(cryptoId)) {
      _favorites.remove(cryptoId);
    } else {
      _favorites.add(cryptoId);
    }
    await prefs.setStringList('favorites', _favorites);
    
    // Mettre à jour la liste des favoris
    _favoriteCryptos.removeWhere((crypto) => crypto.id == cryptoId);
    
    if (mounted) {
      setState(() {});
    }
  }

  void _filterCryptos(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
    });
  }

  List<CryptoItem> get _filteredCryptos {
    if (_searchQuery.isEmpty) {
      return _favoriteCryptos;
    }
    return _favoriteCryptos.where((crypto) {
      return crypto.name.toLowerCase().contains(_searchQuery) ||
          crypto.symbol.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.teal[50],
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text(
          'Mes Favoris',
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
                // Barre de recherche
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    onChanged: _filterCryptos,
                    decoration: InputDecoration(
                      hintText: 'Rechercher dans les favoris...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: isDark ? Colors.grey[800] : Colors.white,
                    ),
                  ),
                ),
                // Liste des favoris
                Expanded(
                  child: _favoriteCryptos.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.favorite_border,
                                size: 64,
                                color: isDark ? Colors.white70 : Colors.grey[600],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Aucun favori',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white70 : Colors.grey[700],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Ajoutez des cryptomonnaies à vos favoris\nen cliquant sur l\'icône cœur',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark ? Colors.white60 : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        )
                      : _filteredCryptos.isEmpty
                          ? Center(
                              child: Text(
                                'Aucun favori ne correspond à votre recherche',
                                style: TextStyle(
                                  color: isDark ? Colors.white70 : Colors.teal[700],
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _loadFavoriteCryptos,
                              color: Colors.teal,
                              child: ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: _filteredCryptos.length,
                                itemBuilder: (context, index) {
                                  final crypto = _filteredCryptos[index];
                                  return CryptoCardWithPrice(
                                    crypto: crypto,
                                    formatPrice: widget.formatPrice,
                                    isFavorite: _favorites.contains(crypto.id),
                                    onFavoriteToggle: () => _toggleFavorite(crypto.id),
                                  );
                                },
                              ),
                            ),
                ),
              ],
            ),
    );
  }
}
