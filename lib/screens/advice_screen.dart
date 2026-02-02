import 'package:flutter/material.dart';
import '../models/crypto_prediction.dart';
import '../services/prediction_service.dart';
import '../services/auth_service.dart';
import 'auth/login_screen.dart';
import 'crypto_tracker_page.dart';

class AdviceScreen extends StatefulWidget {
  final Function(bool) toggleTheme;
  
  const AdviceScreen({super.key, required this.toggleTheme});

  @override
  State<AdviceScreen> createState() => _AdviceScreenState();
}

class _AdviceScreenState extends State<AdviceScreen> {
  List<CryptoPrediction> predictions = [];
  bool isLoading = true;
  bool isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkAuth();
    _loadPredictions();
  }

  Future<void> _checkAuth() async {
    final loggedIn = await AuthService.isLoggedIn();
    setState(() {
      isLoggedIn = loggedIn;
    });
    
    if (!loggedIn) {
      // Rediriger vers la page de login
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => LoginScreen(toggleTheme: widget.toggleTheme),
            ),
          );
        }
      });
    }
  }

  Future<void> _handleLogout() async {
    await AuthService.logout();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => CryptoTrackerPage(toggleTheme: widget.toggleTheme),
        ),
      );
    }
  }

  Future<void> _loadPredictions() async {
    setState(() {
      isLoading = true;
    });

    // Charger les prédictions depuis le service
    final loadedPredictions = await PredictionService.loadPredictions();
    
    // Si aucune prédiction n'est sauvegardée, créer des exemples
    // TODO: Remplacer par vos vraies prédictions depuis votre algorithme
    if (loadedPredictions.isEmpty) {
      // Données d'exemple - À remplacer par vos vraies prédictions
      final examplePredictions = [
        CryptoPrediction(
          id: '1',
          name: 'Bitcoin',
          symbol: 'BTC',
          currentPrice: 45000.0,
          predictedPrice: 52000.0,
          confidence: 85.0,
          timeframe: 'Cette semaine',
          reason: 'Signal d\'achat fort détecté par l\'algorithme. Momentum positif et volume en hausse.',
          dateAdded: DateTime.now(),
          algorithmNote: 'Indicateurs techniques: RSI favorable, support solide à 44k',
        ),
        CryptoPrediction(
          id: '2',
          name: 'Ethereum',
          symbol: 'ETH',
          currentPrice: 2800.0,
          predictedPrice: 3200.0,
          confidence: 78.0,
          timeframe: 'Cette semaine',
          reason: 'Mise à jour réseau positive. Activité DeFi en croissance.',
          dateAdded: DateTime.now(),
          algorithmNote: 'Analyse sentiment: Très positif sur les réseaux sociaux',
        ),
        CryptoPrediction(
          id: '3',
          name: 'Solana',
          symbol: 'SOL',
          currentPrice: 120.0,
          predictedPrice: 145.0,
          confidence: 72.0,
          timeframe: 'Ce mois',
          reason: 'Adoption croissante, nouveaux projets sur la blockchain.',
          dateAdded: DateTime.now(),
          algorithmNote: 'Volume de transactions en hausse de 30%',
        ),
      ];
      
      // Sauvegarder les exemples (à supprimer quand vous ajouterez vos vraies prédictions)
      await PredictionService.savePredictions(examplePredictions);
      
      setState(() {
        predictions = examplePredictions;
        isLoading = false;
      });
    } else {
      setState(() {
        predictions = loadedPredictions;
        isLoading = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    if (!isLoggedIn) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.teal[50],
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text(
          'Conseils & Prédictions',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Déconnexion',
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
              ),
            )
          : predictions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.trending_up,
                        size: 80,
                        color: Colors.teal,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Aucune prédiction disponible',
                        style: TextStyle(
                          fontSize: 18,
                          color: isDark ? Colors.white70 : Colors.teal[700],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Les prédictions seront ajoutées bientôt',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white54 : Colors.teal[600],
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadPredictions,
                  color: Colors.teal,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.orange[200]!),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, color: Colors.orange),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Ces prédictions sont basées sur notre algorithme d\'analyse. Investissez avec prudence.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.orange[900],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      ...predictions.map((prediction) => _buildPredictionCard(prediction, isDark)),
                    ],
                  ),
                ),
    );
  }

  Widget _buildPredictionCard(CryptoPrediction prediction, bool isDark) {
    final gain = prediction.potentialGain;
    final isPositive = gain > 0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withOpacity(0.1),
            blurRadius: 10,
          ),
        ],
        border: Border.all(
          color: isPositive ? Colors.green.withOpacity(0.3) : Colors.red.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.teal.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        prediction.symbol,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prediction.name,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.teal,
                          ),
                        ),
                        Text(
                          prediction.timeframe,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white70 : Colors.teal[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isPositive
                        ? Colors.green.withOpacity(0.2)
                        : Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${isPositive ? '+' : ''}${gain.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isPositive ? Colors.green[700] : Colors.red[700],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildPriceInfo(
                    'Prix actuel',
                    '\$${prediction.currentPrice.toStringAsFixed(2)}',
                    isDark,
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: Colors.grey[300],
                ),
                Expanded(
                  child: _buildPriceInfo(
                    'Prix prédit',
                    '\$${prediction.predictedPrice.toStringAsFixed(2)}',
                    isDark,
                    isHighlight: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Icon(Icons.analytics, size: 16, color: Colors.teal),
                const SizedBox(width: 8),
                Text(
                  'Confiance: ${prediction.confidence.toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.teal,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 100,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: prediction.confidence / 100,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.teal,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.teal[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.lightbulb, size: 16, color: Colors.teal),
                      const SizedBox(width: 8),
                      Text(
                        'Raison',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal[900],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    prediction.reason,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.teal[800],
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            if (prediction.algorithmNote != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.code, size: 16, color: Colors.blue),
                        const SizedBox(width: 8),
                        Text(
                          'Note de l\'algorithme',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[900],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      prediction.algorithmNote!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue[800],
                        fontStyle: FontStyle.italic,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPriceInfo(String label, String value, bool isDark, {bool isHighlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.white70 : Colors.teal[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isHighlight ? Colors.teal : (isDark ? Colors.white : Colors.teal[800]),
          ),
        ),
      ],
    );
  }
}

