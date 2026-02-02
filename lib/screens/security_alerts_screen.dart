import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/crypto_item.dart';
import '../services/cache_service.dart';
import 'crypto_detail_screen.dart';

class SecurityArticle {
  final String title;
  final String content;
  final IconData icon;
  final Color color;
  final List<String> tips;

  SecurityArticle({
    required this.title,
    required this.content,
    required this.icon,
    required this.color,
    required this.tips,
  });
}

class SuspiciousMovement {
  final CryptoItem crypto;
  final double changePercent;
  final String reason;
  final DateTime detectedAt;
  final bool isPump; // true = hausse suspecte, false = dump suspect

  SuspiciousMovement({
    required this.crypto,
    required this.changePercent,
    required this.reason,
    required this.detectedAt,
    required this.isPump,
  });
}

class SecurityAlertsScreen extends StatefulWidget {
  final String Function(double) formatPrice;
  final Function(bool) toggleTheme;

  const SecurityAlertsScreen({
    super.key,
    required this.formatPrice,
    required this.toggleTheme,
  });

  @override
  State<SecurityAlertsScreen> createState() => _SecurityAlertsScreenState();
}

class _SecurityAlertsScreenState extends State<SecurityAlertsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<CryptoItem> _cryptos = [];
  List<SuspiciousMovement> _suspiciousMovements = [];
  bool _isLoading = true;
  bool _isScanning = false;

  final List<SecurityArticle> _securityArticles = [
    SecurityArticle(
      title: 'Les Techniques de Phishing les Plus Courantes',
      content:
          'Les hackers utilisent plusieurs techniques pour voler vos cryptomonnaies. Voici les plus courantes :\n\n'
          '1. **Emails frauduleux** : Les escrocs envoient des emails qui ressemblent à ceux de vraies plateformes (Coinbase, Binance, etc.) avec des liens vers de faux sites.\n\n'
          '2. **Faux sites web** : Des sites qui copient l\'apparence des vrais sites mais avec des URLs légèrement différentes (coinbose.com au lieu de coinbase.com).\n\n'
          '3. **Messages sur les réseaux sociaux** : Des comptes qui se font passer pour des influenceurs crypto et promettent de "doubler" vos cryptos.\n\n'
          '4. **Applications malveillantes** : Des apps qui volent vos clés privées ou vos phrases de récupération.',
      icon: Icons.email,
      color: Colors.red,
      tips: [
        'Vérifiez toujours l\'URL dans la barre d\'adresse',
        'Ne cliquez jamais sur des liens dans des emails non sollicités',
        'Téléchargez les apps uniquement depuis les stores officiels',
        'Méfiez-vous des offres "trop belles pour être vraies"',
      ],
    ),
    SecurityArticle(
      title: 'Comment les Hackers Volent les Wallets',
      content:
          'Les hackers utilisent plusieurs méthodes pour accéder à vos wallets :\n\n'
          '1. **Keyloggers** : Des logiciels malveillants qui enregistrent tout ce que vous tapez, y compris vos mots de passe et phrases de récupération.\n\n'
          '2. **Malware de portefeuille** : Des virus qui scannent votre ordinateur à la recherche de fichiers de wallet et volent les clés privées.\n\n'
          '3. **Ingénierie sociale** : Les hackers vous contactent en se faisant passer pour le support technique et vous demandent vos informations.\n\n'
          '4. **Attaques de phishing ciblées** : Des emails personnalisés qui semblent provenir de sources fiables.',
      icon: Icons.security,
      color: Colors.orange,
      tips: [
        'Utilisez un antivirus à jour',
        'Ne stockez jamais vos clés privées sur votre ordinateur',
        'Utilisez un hardware wallet pour de gros montants',
        'Ne partagez jamais vos informations avec qui que ce soit',
      ],
    ),
    SecurityArticle(
      title: 'Les Arnaques de "Pump and Dump"',
      content:
          'Le "pump and dump" est une manipulation de marché où des groupes organisent une hausse artificielle du prix d\'une crypto, puis vendent en masse, laissant les autres investisseurs avec des pertes.\n\n'
          '**Comment ça fonctionne :**\n'
          '1. Un groupe achète beaucoup d\'une crypto peu connue\n'
          '2. Ils créent du "hype" sur les réseaux sociaux\n'
          '3. Le prix monte rapidement (pump)\n'
          '4. Ils vendent tout en même temps (dump)\n'
          '5. Le prix s\'effondre, les autres perdent leur argent\n\n'
          '**Signes d\'alerte :**\n'
          '- Promesses de gains rapides\n'
          '- Pression pour agir rapidement\n'
          '- Hausse soudaine et inexpliquée du prix\n'
          '- Beaucoup de "shilling" sur les réseaux sociaux',
      icon: Icons.trending_up,
      color: Colors.purple,
      tips: [
        'Méfiez-vous des hausses soudaines et inexpliquées',
        'Ne suivez pas les conseils d\'inconnus sur les réseaux sociaux',
        'Faites vos propres recherches avant d\'investir',
        'Si ça semble trop beau pour être vrai, c\'est probablement une arnaque',
      ],
    ),
    SecurityArticle(
      title: 'Protection Contre les Arnaques de Rug Pull',
      content:
          'Un "rug pull" est quand les créateurs d\'un projet crypto disparaissent avec l\'argent des investisseurs.\n\n'
          '**Comment les escrocs procèdent :**\n'
          '1. Ils créent un projet crypto qui semble légitime\n'
          '2. Ils font de la publicité et attirent des investisseurs\n'
          '3. Les gens achètent la crypto\n'
          '4. Les créateurs retirent tout l\'argent et disparaissent\n'
          '5. La crypto devient sans valeur\n\n'
          '**Comment se protéger :**\n'
          '- Vérifiez l\'identité des créateurs\n'
          '- Regardez si le code est "open source" et vérifiable\n'
          '- Méfiez-vous des projets sans équipe identifiable\n'
          '- Ne investissez que ce que vous pouvez perdre',
      icon: Icons.warning,
      color: Colors.red,
      tips: [
        'Recherchez l\'équipe derrière le projet',
        'Vérifiez si le code est audité par des experts',
        'Méfiez-vous des projets avec des promesses irréalistes',
        'Commencez avec de petits montants pour tester',
      ],
    ),
    SecurityArticle(
      title: 'Sécuriser Votre Phrase de Récupération',
      content:
          'Votre phrase de récupération (seed phrase) est la clé de votre wallet. Si quelqu\'un la vole, il peut voler toutes vos cryptos.\n\n'
          '**Méthodes de stockage sécurisées :**\n'
          '1. **Papier** : Écrivez-la sur du papier et gardez-la dans un endroit sûr (coffre-fort)\n'
          '2. **Plaque métallique** : Résiste au feu et à l\'eau\n'
          '3. **Coffre-fort bancaire** : Pour les gros montants\n\n'
          '**À NE JAMAIS FAIRE :**\n'
          '- Prendre une photo de votre phrase\n'
          '- La stocker sur votre ordinateur ou téléphone\n'
          '- L\'envoyer par email ou message\n'
          '- La partager avec qui que ce soit',
      icon: Icons.vpn_key,
      color: Colors.blue,
      tips: [
        'Écrivez votre phrase à la main',
        'Vérifiez l\'orthographe de chaque mot',
        'Gardez plusieurs copies dans des endroits sûrs',
        'Ne la montrez jamais à personne, même au support',
      ],
    ),
    SecurityArticle(
      title: 'Détecter les Mouvements Suspects',
      content:
          'Les mouvements de prix soudains et importants peuvent indiquer des manipulations de marché ou des arnaques.\n\n'
          '**Signes d\'alerte :**\n'
          '- Hausse de plus de 50% en quelques heures sans raison\n'
          '- Baisse soudaine de plus de 30% sans nouvelles\n'
          '- Volume de trading anormalement élevé\n'
          '- Prix qui monte puis s\'effondre rapidement\n\n'
          '**Que faire si vous détectez un mouvement suspect :**\n'
          '1. Ne paniquez pas et ne vendez pas immédiatement\n'
          '2. Recherchez les raisons du mouvement\n'
          '3. Vérifiez les sources d\'information officielles\n'
          '4. Si c\'est suspect, attendez avant d\'investir',
      icon: Icons.notifications_active,
      color: Colors.amber,
      tips: [
        'Surveillez les mouvements de prix inhabituels',
        'Ne suivez pas les mouvements de foule',
        'Faites vos propres recherches',
        'Investissez seulement ce que vous pouvez perdre',
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadCryptos();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
            _cryptos = cryptos;
            _isLoading = false;
          });
          _detectSuspiciousMovements();
        }
      }

      // Charger depuis l'API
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
          _cryptos = allCryptos.isNotEmpty ? allCryptos : _cryptos;
          _isLoading = false;
        });
        _detectSuspiciousMovements();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _detectSuspiciousMovements() async {
    setState(() {
      _isScanning = true;
      _suspiciousMovements = [];
    });

    final List<SuspiciousMovement> movements = [];

    for (var crypto in _cryptos) {
      try {
        // Récupérer les données historiques pour détecter les mouvements anormaux
        final response = await http.get(
          Uri.parse(
            'https://api.coingecko.com/api/v3/coins/${crypto.id}?localization=false&tickers=false&market_data=true&community_data=false&developer_data=false&sparkline=false',
          ),
        ).timeout(const Duration(seconds: 20)); // Timeout augmenté pour les connexions mobiles lentes

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final marketData = data['market_data'];
          
          final priceChange24h = (marketData['price_change_percentage_24h'] ?? 0).toDouble();
          final priceChange7d = (marketData['price_change_percentage_7d'] ?? 0).toDouble();
          final volume24h = (marketData['total_volume']?['usd'] ?? 0).toDouble();
          final marketCap = (marketData['market_cap']?['usd'] ?? 0).toDouble();
          
          // Détecter les mouvements suspects
          // Hausse suspecte (pump) : +50% en 24h ou +100% en 7j
          if (priceChange24h > 50 || priceChange7d > 100) {
            String reason = '';
            if (priceChange24h > 50) {
              reason = 'Hausse suspecte de +${priceChange24h.toStringAsFixed(1)}% en 24h';
            } else if (priceChange7d > 100) {
              reason = 'Hausse suspecte de +${priceChange7d.toStringAsFixed(1)}% en 7 jours';
            }
            
            movements.add(SuspiciousMovement(
              crypto: crypto,
              changePercent: priceChange24h > 50 ? priceChange24h : priceChange7d,
              reason: reason,
              detectedAt: DateTime.now(),
              isPump: true,
            ));
          }
          
          // Baisse suspecte (dump) : -30% en 24h ou -50% en 7j
          if (priceChange24h < -30 || priceChange7d < -50) {
            String reason = '';
            if (priceChange24h < -30) {
              reason = 'Baisse suspecte de ${priceChange24h.toStringAsFixed(1)}% en 24h';
            } else if (priceChange7d < -50) {
              reason = 'Baisse suspecte de ${priceChange7d.toStringAsFixed(1)}% en 7 jours';
            }
            
            movements.add(SuspiciousMovement(
              crypto: crypto,
              changePercent: priceChange24h < -30 ? priceChange24h.abs() : priceChange7d.abs(),
              reason: reason,
              detectedAt: DateTime.now(),
              isPump: false,
            ));
          }
        }
      } catch (e) {
        // Ignorer les erreurs individuelles
      }
    }

    // Trier par changement décroissant
    movements.sort((a, b) => b.changePercent.compareTo(a.changePercent));

    if (mounted) {
      setState(() {
        _suspiciousMovements = movements;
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
        backgroundColor: Colors.red,
        title: const Text(
          'Alertes de Sécurité',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Articles Sécurité'),
            Tab(text: 'Mouvements Suspects'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => widget.toggleTheme(!isDark),
            tooltip: isDark ? 'Mode clair' : 'Mode sombre',
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildArticlesTab(isDark),
          _buildSuspiciousMovementsTab(isDark),
        ],
      ),
    );
  }

  Widget _buildArticlesTab(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.red.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Column(
              children: [
                Icon(Icons.security, size: 48, color: Colors.red[700]),
                const SizedBox(height: 12),
                Text(
                  'Comment les Hackers Dépouillent les Gens',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Apprenez à reconnaître et éviter les techniques des escrocs',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Articles
          ..._securityArticles.map((article) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: _buildArticleCard(article, isDark),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildArticleCard(SecurityArticle article, bool isDark) {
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
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: article.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(article.icon, color: article.color, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    article.title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: article.color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              article.content,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white70 : Colors.grey[800],
                height: 1.6,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.green.withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle, size: 20, color: Colors.green[700]),
                      const SizedBox(width: 8),
                      Text(
                        'Conseils de Protection',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...article.tips.map((tip) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.arrow_right, size: 16, color: Colors.green[700]),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              tip,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.green[900],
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
          ],
        ),
      ),
    );
  }

  Widget _buildSuspiciousMovementsTab(bool isDark) {
    return Column(
      children: [
        // En-tête avec bouton de scan
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.orange.withOpacity(0.1),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.warning_amber, color: Colors.orange[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mouvements de Prix Suspects',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[700],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Ces cryptos ont des mouvements de prix inhabituels qui pourraient indiquer des manipulations de marché.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.orange[900],
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _isScanning ? null : _detectSuspiciousMovements,
                icon: _isScanning
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.refresh),
                label: Text(_isScanning ? 'Scan en cours...' : 'Scanner les mouvements'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        // Liste des mouvements suspects
        Expanded(
          child: _isScanning
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : _suspiciousMovements.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 64,
                            color: Colors.green[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Aucun mouvement suspect détecté',
                            style: TextStyle(
                              fontSize: 16,
                              color: isDark ? Colors.white70 : Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tous les mouvements de prix semblent normaux',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.white60 : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _suspiciousMovements.length,
                      itemBuilder: (context, index) {
                        final movement = _suspiciousMovements[index];
                        return _buildSuspiciousMovementCard(movement, isDark);
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildSuspiciousMovementCard(SuspiciousMovement movement, bool isDark) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: movement.isPump ? Colors.green : Colors.red,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CryptoDetailScreen(
                crypto: movement.crypto,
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
                  if (movement.crypto.imageUrl != null)
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: NetworkImage(movement.crypto.imageUrl!),
                    )
                  else
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: movement.crypto.iconColor,
                      child: Text(
                        movement.crypto.symbol[0],
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          movement.crypto.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          movement.crypto.symbol,
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white70 : Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Badge d'alerte
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: movement.isPump
                          ? Colors.green.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: movement.isPump ? Colors.green : Colors.red,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          movement.isPump ? Icons.trending_up : Icons.trending_down,
                          size: 16,
                          color: movement.isPump ? Colors.green[700] : Colors.red[700],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          movement.isPump ? 'PUMP' : 'DUMP',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: movement.isPump ? Colors.green[700] : Colors.red[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Raison de l'alerte
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.orange.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber, size: 20, color: Colors.orange[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mouvement suspect détecté',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange[700],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            movement.reason,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.orange[900],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Variation
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Prix actuel',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white70 : Colors.grey[700],
                        ),
                      ),
                      Text(
                        widget.formatPrice(movement.crypto.price),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Variation',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white70 : Colors.grey[700],
                        ),
                      ),
                      Text(
                        '${movement.crypto.isPositive ? '+' : ''}${movement.crypto.change.toStringAsFixed(2)}%',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: movement.isPump ? Colors.green[700] : Colors.red[700],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Avertissement
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 16, color: Colors.red[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        movement.isPump
                            ? '⚠️ Attention : Une hausse soudaine peut indiquer un "pump and dump". Ne suivez pas la foule sans réfléchir.'
                            : '⚠️ Attention : Une baisse soudaine peut indiquer une manipulation ou des problèmes. Soyez prudent.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.red[900],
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
    );
  }
}
