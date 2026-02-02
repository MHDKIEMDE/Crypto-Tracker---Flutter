import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/user_progress_service.dart';
import '../services/course_questions_service.dart';
import 'auth/login_screen.dart';
import 'crypto_tracker_page.dart';
import 'level_test_screen.dart';
import 'course_detail_screen.dart';

class AdvancedCoursesScreen extends StatefulWidget {
  final Function(bool) toggleTheme;

  const AdvancedCoursesScreen({super.key, required this.toggleTheme});

  @override
  State<AdvancedCoursesScreen> createState() => _AdvancedCoursesScreenState();
}

class _AdvancedCoursesScreenState extends State<AdvancedCoursesScreen> {
  bool isLoggedIn = false;
  String? userName;
  UserLevel currentLevel = UserLevel.amateur;
  Map<int, bool> levelCompletionStatus = {};
  Map<int, bool> levelUnlockStatus = {};
  Map<int, bool> courseViewedStatus = {};
  Map<int, Map<int, bool>> courseCompletedStatus = {}; // levelIndex -> courseIndex -> completed
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final loggedIn = await AuthService.isLoggedIn();
    if (!loggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => LoginScreen(toggleTheme: widget.toggleTheme),
            ),
          );
        }
      });
      return;
    }

    final user = await AuthService.getUserName();
    final level = await UserProgressService.getUserLevel();
    
    // Charger le statut de tous les niveaux
    final Map<int, bool> completionStatus = {};
    final Map<int, bool> unlockStatus = {};
    final Map<int, bool> viewedStatus = {};
    final Map<int, Map<int, bool>> completedCourses = {};
    
    for (int i = 0; i < UserLevel.values.length; i++) {
      completionStatus[i] = await UserProgressService.isLevelCompleted(i);
      unlockStatus[i] = await UserProgressService.isLevelUnlocked(i);
      viewedStatus[i] = await UserProgressService.isCourseViewed(i);
      
      // Charger le statut de chaque cours individuel
      final levelContent = _getLevelContent(i);
      completedCourses[i] = {};
      for (int j = 0; j < levelContent.length; j++) {
        completedCourses[i]![j] = await UserProgressService.isCourseCompleted(i, j);
      }
    }

    setState(() {
      isLoggedIn = loggedIn;
      userName = user;
      currentLevel = level;
      levelCompletionStatus = completionStatus;
      levelUnlockStatus = unlockStatus;
      courseViewedStatus = viewedStatus;
      courseCompletedStatus = completedCourses;
      isLoading = false;
    });
  }

  Future<void> _refreshLevels() async {
    final level = await UserProgressService.getUserLevel();
    final Map<int, bool> completionStatus = {};
    final Map<int, bool> unlockStatus = {};
    final Map<int, bool> viewedStatus = {};
    final Map<int, Map<int, bool>> completedCourses = {};
    
    for (int i = 0; i < UserLevel.values.length; i++) {
      completionStatus[i] = await UserProgressService.isLevelCompleted(i);
      unlockStatus[i] = await UserProgressService.isLevelUnlocked(i);
      viewedStatus[i] = await UserProgressService.isCourseViewed(i);
      
      // Charger le statut de chaque cours individuel
      final levelContent = _getLevelContent(i);
      completedCourses[i] = {};
      for (int j = 0; j < levelContent.length; j++) {
        completedCourses[i]![j] = await UserProgressService.isCourseCompleted(i, j);
      }
    }

    setState(() {
      currentLevel = level;
      levelCompletionStatus = completionStatus;
      levelUnlockStatus = unlockStatus;
      courseViewedStatus = viewedStatus;
      courseCompletedStatus = completedCourses;
    });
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

  String _getLevelName(int index) {
    switch (index) {
      case 0:
        return 'Amateur';
      case 1:
        return 'Junior';
      case 2:
        return 'Intermédiaire';
      case 3:
        return 'Senior';
      case 4:
        return 'Expert';
      case 5:
        return 'Maître';
      default:
        return 'Débutant';
    }
  }

  Color _getLevelColor(int index) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.amber,
    ];
    return colors[index.clamp(0, colors.length - 1)];
  }

  List<Map<String, dynamic>> _getLevelContent(int levelIndex) {
    final contents = {
      0: [ // Amateur
        {
          'title': 'Introduction aux Cryptomonnaies',
          'description': 'Les bases essentielles pour débuter',
          'icon': Icons.info,
          'points': [
            'Qu\'est-ce qu\'une cryptomonnaie ?',
            'Comment fonctionne la blockchain ?',
            'Portefeuilles et sécurité de base',
            'Comment acheter vos premières cryptos',
            'Comprendre les exchanges',
          ],
        },
        {
          'title': 'Bitcoin et Ethereum',
          'description': 'Les deux cryptos principales',
          'icon': Icons.currency_bitcoin,
          'points': [
            'Histoire et fonctionnement du Bitcoin',
            'Ethereum et les smart contracts',
            'Différences entre les deux',
            'Comment les stocker en sécurité',
          ],
        },
        {
          'title': 'Sécurité de Base',
          'description': 'Protégez vos cryptomonnaies',
          'icon': Icons.security,
          'points': [
            'Clés privées et publiques',
            'Types de portefeuilles (hot vs cold)',
            'Authentification à deux facteurs',
            'Reconnaître les scams',
          ],
        },
      ],
      1: [ // Junior
        {
          'title': 'Analyse Technique de Base',
          'description': 'Lire les graphiques',
          'icon': Icons.show_chart,
          'points': [
            'Support et résistance',
            'Tendances haussières et baissières',
            'Volumes de trading',
            'Indicateurs simples (RSI, MACD)',
          ],
        },
        {
          'title': 'Types d\'Ordres',
          'description': 'Maîtriser les ordres de trading',
          'icon': Icons.swap_horiz,
          'points': [
            'Ordre au marché',
            'Ordre limité',
            'Stop-loss et take-profit',
            'Quand utiliser chaque type',
          ],
        },
        {
          'title': 'Gestion du Risque',
          'description': 'Protéger votre capital',
          'icon': Icons.shield,
          'points': [
            'Règle du 1-2%',
            'Ratio risque/récompense',
            'Diversification',
            'Position sizing',
          ],
        },
      ],
      2: [ // Intermédiaire
        {
          'title': 'Indicateurs Techniques Avancés',
          'description': 'Outils d\'analyse puissants',
          'icon': Icons.analytics,
          'points': [
            'Bollinger Bands',
            'Fibonacci Retracements',
            'Ichimoku Cloud',
            'ADX et force de tendance',
          ],
        },
        {
          'title': 'Patterns de Chandeliers',
          'description': 'Reconnaître les patterns',
          'icon': Icons.candlestick_chart,
          'points': [
            'Patterns haussiers',
            'Patterns baissiers',
            'Patterns de retournement',
            'Confirmation des patterns',
          ],
        },
        {
          'title': 'Stratégies de Trading',
          'description': 'Approches structurées',
          'icon': Icons.trending_up,
          'points': [
            'Scalping',
            'Day Trading',
            'Swing Trading',
            'Choisir sa stratégie',
          ],
        },
      ],
      3: [ // Senior
        {
          'title': 'Analyse Multi-Timeframe',
          'description': 'Vue d\'ensemble du marché',
          'icon': Icons.timeline,
          'points': [
            'Alignement des timeframes',
            'Tendance principale vs tendance secondaire',
            'Divergences entre timeframes',
            'Meilleur timing d\'entrée',
          ],
        },
        {
          'title': 'Gestion Avancée des Positions',
          'description': 'Optimiser vos trades',
          'icon': Icons.account_balance,
          'points': [
            'Pyramiding',
            'Trailing stops',
            'Scaling in/out',
            'Gestion émotionnelle',
          ],
        },
        {
          'title': 'Analyse des Volumes',
          'description': 'Comprendre la liquidité',
          'icon': Icons.bar_chart,
          'points': [
            'Volume Profile',
            'On-Balance Volume (OBV)',
            'VWAP',
            'Divergences volume/prix',
          ],
        },
      ],
      4: [ // Expert
        {
          'title': 'DeFi Avancé',
          'description': 'Finance décentralisée',
          'icon': Icons.account_balance_wallet,
          'points': [
            'Yield Farming',
            'Liquidity Mining',
            'Impermanent Loss',
            'Stratégies DeFi complexes',
          ],
        },
        {
          'title': 'Arbitrage et Market Making',
          'description': 'Stratégies avancées',
          'icon': Icons.compare_arrows,
          'points': [
            'Arbitrage entre exchanges',
            'Arbitrage triangulaire',
            'Market making',
            'Bot trading',
          ],
        },
        {
          'title': 'Analyse Fondamentale',
          'description': 'Évaluer les projets',
          'icon': Icons.assessment,
          'points': [
            'Whitepaper analysis',
            'Tokenomics',
            'Équipe et partenariats',
            'Roadmap et développement',
          ],
        },
      ],
      5: [ // Maître
        {
          'title': 'Stratégies Institutionnelles',
          'description': 'Approche professionnelle',
          'icon': Icons.business,
          'points': [
            'Gestion de portefeuille institutionnel',
            'Hedging avancé',
            'Options et futures',
            'Stratégies quantitatives',
          ],
        },
        {
          'title': 'Création de Stratégies',
          'description': 'Développer vos propres systèmes',
          'icon': Icons.build,
          'points': [
            'Backtesting',
            'Optimisation de paramètres',
            'Gestion du risque systémique',
            'Automatisation complète',
          ],
        },
        {
          'title': 'Mentorat et Leadership',
          'description': 'Partager vos connaissances',
          'icon': Icons.school,
          'points': [
            'Enseigner le trading',
            'Créer une communauté',
            'Analyses de marché publiques',
            'Développer votre réputation',
          ],
        },
      ],
    };
    
    return contents[levelIndex] ?? [];
  }

  // Cette méthode a été déplacée vers CourseQuestionsService pour éviter les imports circulaires
  // Utilisez CourseQuestionsService.getCourseQuestions() à la place
  @Deprecated('Utilisez CourseQuestionsService.getCourseQuestions() à la place')
  static List<Map<String, dynamic>> getCourseQuestions(int levelIndex, int courseIndex) {
    // Rediriger vers le service
    return CourseQuestionsService.getCourseQuestions(levelIndex, courseIndex);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
          ),
        ),
      );
    }

    if (!isLoggedIn) {
      return const SizedBox.shrink();
    }

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.teal[50],
      appBar: AppBar(
        backgroundColor: Colors.purple,
        title: const Text(
          'Cours Avancés',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshLevels,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête avec niveau actuel
              _buildLevelHeader(isDark),
              const SizedBox(height: 24),
              
              // Liste des niveaux
              Text(
                'Niveaux de Formation',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.teal,
                ),
              ),
              const SizedBox(height: 16),
              
              // Cartes des niveaux
              ...List.generate(UserLevel.values.length, (index) {
                return _buildLevelCard(
                  context,
                  index,
                  isDark,
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLevelHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple[700]!, Colors.purple[400]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.school, size: 40, color: Colors.white),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Niveau Actuel : ${_getLevelName(currentLevel.index)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Bienvenue${userName != null ? ', $userName' : ''} !',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLevelCard(BuildContext context, int levelIndex, bool isDark) {
    final isUnlocked = levelUnlockStatus[levelIndex] ?? false;
    final isCompleted = levelCompletionStatus[levelIndex] ?? false;
    final isCourseViewed = courseViewedStatus[levelIndex] ?? false;
    final levelColor = _getLevelColor(levelIndex);
    final content = _getLevelContent(levelIndex);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked
              ? levelColor
              : Colors.grey.withOpacity(0.3),
          width: isUnlocked ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête du niveau
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isUnlocked
                  ? levelColor.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isUnlocked ? levelColor : Colors.grey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: isCompleted
                        ? const Icon(Icons.check, color: Colors.white, size: 30)
                        : Text(
                            '${levelIndex + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Niveau ${levelIndex + 1} : ${_getLevelName(levelIndex)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (isCompleted)
                        Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.green, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              'Complété',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.green,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        )
                      else if (!isUnlocked)
                        Row(
                          children: [
                            Icon(Icons.lock, color: Colors.grey, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              'Débloquez le niveau précédent',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        )
                      else if (isCourseViewed)
                        Row(
                          children: [
                            Icon(Icons.menu_book, color: Colors.blue, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              'Cours consulté - Prêt pour le test',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        )
                      else
                        Row(
                          children: [
                            Icon(Icons.menu_book_outlined, color: Colors.orange, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              'Consultez le cours d\'abord',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                if (isUnlocked && !isCompleted)
                  Icon(Icons.arrow_forward, color: levelColor),
              ],
            ),
          ),

          // Contenu du niveau
          if (isUnlocked) ...[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Contenu du niveau :',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Liste des cours individuels
                  ...content.asMap().entries.map((entry) {
                    final courseIndex = entry.key;
                    final course = entry.value;
                    final courseCompleted = courseCompletedStatus[levelIndex]?[courseIndex] ?? false;
                    return _buildIndividualCourseItem(
                      context,
                      levelIndex,
                      courseIndex,
                      course,
                      levelColor,
                      isDark,
                      courseCompleted,
                    );
                  }),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIndividualCourseItem(
    BuildContext context,
    int levelIndex,
    int courseIndex,
    Map<String, dynamic> course,
    Color color,
    bool isDark,
    bool courseCompleted,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: courseCompleted
              ? Colors.green
              : color.withOpacity(0.3),
          width: courseCompleted ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CourseDetailScreen(
                levelIndex: levelIndex,
                courseIndex: courseIndex,
                levelName: _getLevelName(levelIndex),
                course: course,
                levelColor: color,
                toggleTheme: widget.toggleTheme,
              ),
            ),
          );
          
          if (result == true) {
            await _refreshLevels();
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: courseCompleted
                      ? Colors.green
                      : color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: courseCompleted
                      ? const Icon(Icons.check, color: Colors.white, size: 28)
                      : Icon(
                          course['icon'] as IconData,
                          color: color,
                          size: 28,
                        ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course['title'] as String,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      course['description'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white70 : Colors.grey[700],
                      ),
                    ),
                    if (courseCompleted) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            'Test réussi',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.green,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: isDark ? Colors.white70 : Colors.grey,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
