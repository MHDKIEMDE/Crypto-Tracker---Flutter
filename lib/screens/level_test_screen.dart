import 'package:flutter/material.dart';
import '../services/user_progress_service.dart';
import 'dart:math';

class LevelTestScreen extends StatefulWidget {
  final int levelIndex;
  final String levelName;

  const LevelTestScreen({
    super.key,
    required this.levelIndex,
    required this.levelName,
  });

  @override
  State<LevelTestScreen> createState() => _LevelTestScreenState();
}

class _LevelTestScreenState extends State<LevelTestScreen> {
  int currentQuestionIndex = 0;
  int score = 0;
  int? selectedAnswer;
  bool testCompleted = false;
  bool testPassed = false;
  List<Map<String, dynamic>> questions = [];
  List<int> userAnswers = [];

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  void _loadQuestions() {
    // Générer des questions selon le niveau
    questions = _getQuestionsForLevel(widget.levelIndex);
    userAnswers = List.filled(questions.length, -1);
  }

  List<Map<String, dynamic>> _getQuestionsForLevel(int levelIndex) {
    // Questions pour chaque niveau
    final allQuestions = {
      0: [ // Amateur
        {
          'question': 'Qu\'est-ce qu\'une blockchain ?',
          'answers': [
            'Une base de données distribuée et sécurisée',
            'Une cryptomonnaie',
            'Un type de portefeuille',
            'Un exchange',
          ],
          'correct': 0,
        },
        {
          'question': 'Quelle est la principale caractéristique du Bitcoin ?',
          'answers': [
            'C\'est la première cryptomonnaie décentralisée',
            'Elle est contrôlée par une banque',
            'Elle n\'a pas de valeur',
            'Elle est uniquement numérique',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'une clé privée ?',
          'answers': [
            'Un code secret pour accéder à vos cryptos',
            'Une clé publique',
            'Un mot de passe d\'exchange',
            'Une adresse de portefeuille',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'un portefeuille froid (cold wallet) ?',
          'answers': [
            'Un portefeuille non connecté à Internet',
            'Un portefeuille en ligne',
            'Un exchange',
            'Une application mobile',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que l\'authentification à deux facteurs (2FA) ?',
          'answers': [
            'Une double vérification de sécurité',
            'Deux mots de passe',
            'Deux comptes',
            'Deux exchanges',
          ],
          'correct': 0,
        },
      ],
      1: [ // Junior
        {
          'question': 'Qu\'est-ce qu\'un support en analyse technique ?',
          'answers': [
            'Un niveau où le prix rebondit souvent',
            'Un niveau où le prix casse',
            'Un indicateur technique',
            'Une moyenne mobile',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'un ordre stop-loss ?',
          'answers': [
            'Un ordre pour limiter les pertes',
            'Un ordre pour prendre des profits',
            'Un ordre au marché',
            'Un ordre limité',
          ],
          'correct': 0,
        },
        {
          'question': 'Quelle est la règle du 1-2% en gestion du risque ?',
          'answers': [
            'Ne risquer que 1-2% du capital par trade',
            'Investir 1-2% de son capital',
            'Gagner 1-2% par jour',
            'Avoir 1-2 cryptos dans son portefeuille',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que le RSI (Relative Strength Index) ?',
          'answers': [
            'Un indicateur de momentum',
            'Un type de cryptomonnaie',
            'Un exchange',
            'Un portefeuille',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'un ratio risque/récompense de 1:2 ?',
          'answers': [
            'Risquer 1€ pour gagner 2€',
            'Risquer 2€ pour gagner 1€',
            'Avoir 1 crypto et 2 exchanges',
            'Investir 1€ et gagner 2€',
          ],
          'correct': 0,
        },
      ],
      2: [ // Intermédiaire
        {
          'question': 'Que mesurent les Bollinger Bands ?',
          'answers': [
            'La volatilité du prix',
            'Le volume de trading',
            'Le nombre de transactions',
            'La capitalisation boursière',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'un pattern de chandelier "Hammer" ?',
          'answers': [
            'Un signal haussier après une baisse',
            'Un signal baissier',
            'Un indicateur de volume',
            'Un type de support',
          ],
          'correct': 0,
        },
        {
          'question': 'Quelle est la différence entre scalping et swing trading ?',
          'answers': [
            'Le scalping est à très court terme, le swing trading sur plusieurs jours',
            'Ils sont identiques',
            'Le swing trading est plus rapide',
            'Aucune différence',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que le MACD ?',
          'answers': [
            'Un indicateur de momentum et de tendance',
            'Un type de cryptomonnaie',
            'Un exchange',
            'Un portefeuille',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'un Fibonacci Retracement ?',
          'answers': [
            'Des niveaux de retracement basés sur les ratios de Fibonacci',
            'Un indicateur de volume',
            'Un type de support',
            'Une moyenne mobile',
          ],
          'correct': 0,
        },
      ],
      3: [ // Senior
        {
          'question': 'Pourquoi l\'analyse multi-timeframe est importante ?',
          'answers': [
            'Pour avoir une vue complète du marché',
            'Pour trader plus vite',
            'Pour gagner plus d\'argent',
            'Pour éviter les taxes',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'un trailing stop ?',
          'answers': [
            'Un stop-loss qui s\'ajuste automatiquement',
            'Un ordre limité',
            'Un ordre au marché',
            'Un take-profit',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que le VWAP ?',
          'answers': [
            'Prix moyen pondéré par le volume',
            'Un indicateur de momentum',
            'Un type de support',
            'Une moyenne mobile simple',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que le pyramiding ?',
          'answers': [
            'Ajouter progressivement à une position gagnante',
            'Réduire une position',
            'Fermer une position',
            'Ouvrir plusieurs positions',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'une divergence volume/prix ?',
          'answers': [
            'Un signal d\'alerte important',
            'Une confirmation de tendance',
            'Un indicateur de support',
            'Un pattern de chandelier',
          ],
          'correct': 0,
        },
      ],
      4: [ // Expert
        {
          'question': 'Qu\'est-ce que l\'impermanent loss en DeFi ?',
          'answers': [
            'Une perte potentielle lors de la fourniture de liquidité',
            'Une perte permanente',
            'Un gain garanti',
            'Un type de staking',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que l\'arbitrage triangulaire ?',
          'answers': [
            'Utiliser trois cryptos différentes pour profiter des écarts',
            'Acheter sur un exchange et vendre sur un autre',
            'Un type de trading',
            'Une stratégie de staking',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que le tokenomics ?',
          'answers': [
            'L\'économie d\'un token',
            'Un type de cryptomonnaie',
            'Un exchange',
            'Un portefeuille',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que le market making ?',
          'answers': [
            'Fournir de la liquidité au marché',
            'Acheter et vendre rapidement',
            'Un type de scalping',
            'Une stratégie de swing trading',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que le yield farming ?',
          'answers': [
            'Maximiser les rendements en fournissant de la liquidité',
            'Acheter des cryptos',
            'Un type de staking',
            'Un exchange',
          ],
          'correct': 0,
        },
      ],
      5: [ // Maître
        {
          'question': 'Qu\'est-ce que le hedging en trading ?',
          'answers': [
            'Protéger un portefeuille contre les risques',
            'Acheter plus de cryptos',
            'Vendre toutes ses cryptos',
            'Un type de staking',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que le backtesting ?',
          'answers': [
            'Tester une stratégie sur des données historiques',
            'Tester sur le marché réel',
            'Un type d\'analyse technique',
            'Un indicateur',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'une stratégie quantitative ?',
          'answers': [
            'Une stratégie basée sur des modèles mathématiques',
            'Une stratégie manuelle',
            'Un type de scalping',
            'Une analyse fondamentale',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que le risque systémique ?',
          'answers': [
            'Un risque qui affecte tout le marché',
            'Un risque spécifique à une crypto',
            'Un risque de portefeuille',
            'Un risque d\'exchange',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que l\'optimisation de paramètres ?',
          'answers': [
            'Ajuster les paramètres d\'une stratégie pour de meilleurs résultats',
            'Changer de stratégie',
            'Acheter plus de cryptos',
            'Vendre toutes ses positions',
          ],
          'correct': 0,
        },
      ],
    };

    return allQuestions[levelIndex] ?? [];
  }

  void _selectAnswer(int answerIndex) {
    setState(() {
      selectedAnswer = answerIndex;
      userAnswers[currentQuestionIndex] = answerIndex;
    });
  }

  void _nextQuestion() {
    if (selectedAnswer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une réponse'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Vérifier si la réponse est correcte
    if (selectedAnswer == questions[currentQuestionIndex]['correct']) {
      score++;
    }

    if (currentQuestionIndex < questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
        selectedAnswer = userAnswers[currentQuestionIndex] == -1
            ? null
            : userAnswers[currentQuestionIndex];
      });
    } else {
      _completeTest();
    }
  }

  void _previousQuestion() {
    if (currentQuestionIndex > 0) {
      setState(() {
        currentQuestionIndex--;
        selectedAnswer = userAnswers[currentQuestionIndex] == -1
            ? null
            : userAnswers[currentQuestionIndex];
      });
    }
  }

  Future<void> _completeTest() async {
    final percentage = (score / questions.length * 100).round();
    final passed = await UserProgressService.passLevelTest(
      widget.levelIndex,
      score,
      questions.length,
    );

    setState(() {
      testCompleted = true;
      testPassed = passed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (testCompleted) {
      return Scaffold(
        backgroundColor: isDark ? Colors.grey[900] : Colors.teal[50],
        appBar: AppBar(
          backgroundColor: testPassed ? Colors.green : Colors.red,
          title: Text(
            testPassed ? 'Test Réussi !' : 'Test Échoué',
            style: const TextStyle(color: Colors.white),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  testPassed ? Icons.check_circle : Icons.cancel,
                  size: 100,
                  color: testPassed ? Colors.green : Colors.red,
                ),
                const SizedBox(height: 24),
                Text(
                  testPassed
                      ? 'Félicitations !'
                      : 'Dommage, réessayez !',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Score : $score / ${questions.length}',
                  style: TextStyle(
                    fontSize: 24,
                    color: isDark ? Colors.white70 : Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${(score / questions.length * 100).round()}%',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: testPassed ? Colors.green : Colors.red,
                  ),
                ),
                const SizedBox(height: 32),
                if (testPassed)
                  Text(
                    'Vous avez débloqué le niveau suivant !',
                    style: TextStyle(
                      fontSize: 16,
                      color: isDark ? Colors.white70 : Colors.grey[700],
                    ),
                    textAlign: TextAlign.center,
                  )
                else
                  Text(
                    'Vous devez obtenir au moins 70% pour passer.\nRéessayez !',
                    style: TextStyle(
                      fontSize: 16,
                      color: isDark ? Colors.white70 : Colors.grey[700],
                    ),
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, testPassed);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: testPassed ? Colors.green : Colors.orange,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Retour',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.teal[50],
      appBar: AppBar(
        backgroundColor: Colors.purple,
        title: Text(
          'Test : ${widget.levelName}',
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Barre de progression
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.purple.withOpacity(0.1),
            child: Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: (currentQuestionIndex + 1) / questions.length,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.purple),
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  '${currentQuestionIndex + 1} / ${questions.length}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),

          // Question
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Question ${currentQuestionIndex + 1}',
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.white70 : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    questions[currentQuestionIndex]['question'],
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ...List.generate(
                    questions[currentQuestionIndex]['answers'].length,
                    (index) {
                      final isSelected = selectedAnswer == index;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () => _selectAnswer(index),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.purple.withOpacity(0.2)
                                  : isDark
                                      ? Colors.grey[800]
                                      : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.purple
                                    : Colors.grey.withOpacity(0.3),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected
                                        ? Colors.purple
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: isSelected
                                          ? Colors.purple
                                          : Colors.grey,
                                      width: 2,
                                    ),
                                  ),
                                  child: isSelected
                                      ? const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    questions[currentQuestionIndex]['answers']
                                        [index],
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Boutons de navigation
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[800] : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                if (currentQuestionIndex > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _previousQuestion,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Précédent'),
                    ),
                  ),
                if (currentQuestionIndex > 0) const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _nextQuestion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      currentQuestionIndex < questions.length - 1
                          ? 'Suivant'
                          : 'Terminer',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
