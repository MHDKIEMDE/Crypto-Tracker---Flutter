import 'package:flutter/material.dart';
import '../services/user_progress_service.dart';
import '../services/auth_service.dart';
import 'auth/login_screen.dart';

class CourseTestScreen extends StatefulWidget {
  final int levelIndex;
  final int courseIndex;
  final String courseTitle;
  final List<Map<String, dynamic>> questions;
  final Color levelColor;
  final Function(bool)? toggleTheme;

  const CourseTestScreen({
    super.key,
    required this.levelIndex,
    required this.courseIndex,
    required this.courseTitle,
    required this.questions,
    required this.levelColor,
    this.toggleTheme,
  });

  @override
  State<CourseTestScreen> createState() => _CourseTestScreenState();
}

class _CourseTestScreenState extends State<CourseTestScreen> {
  int currentQuestionIndex = 0;
  int score = 0;
  int? selectedAnswer;
  bool testCompleted = false;
  bool testPassed = false;
  List<int> userAnswers = [];
  bool isLoggedIn = false;
  bool showUpgradeMessage = false;

  @override
  void initState() {
    super.initState();
    userAnswers = List.filled(widget.questions.length, -1);
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final loggedIn = await AuthService.isLoggedIn();
    setState(() {
      isLoggedIn = loggedIn;
    });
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
    final question = widget.questions[currentQuestionIndex];
    if (selectedAnswer == question['correct']) {
      setState(() {
        score++;
      });
    }

    if (currentQuestionIndex < widget.questions.length - 1) {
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
    final totalQuestions = widget.questions.length;
    final passed = await UserProgressService.passCourseTest(
      widget.levelIndex,
      widget.courseIndex,
      score,
      totalQuestions,
    );

    // Vérifier si l'utilisateur non connecté a terminé le niveau Amateur
    bool shouldShowUpgrade = false;
    if (!isLoggedIn && widget.levelIndex == 0 && passed) {
      // Vérifier si tous les cours du niveau Amateur sont complétés
      // Le niveau Amateur a 3 cours (indices 0, 1, 2)
      bool allCoursesCompleted = true;
      for (int i = 0; i < 3; i++) {
        final completed = await UserProgressService.isCourseCompleted(0, i);
        if (!completed) {
          allCoursesCompleted = false;
          break;
        }
      }
      shouldShowUpgrade = allCoursesCompleted;
    }

    setState(() {
      testCompleted = true;
      testPassed = passed;
      showUpgradeMessage = shouldShowUpgrade;
    });
  }

  void _restartTest() {
    setState(() {
      currentQuestionIndex = 0;
      score = 0;
      selectedAnswer = null;
      testCompleted = false;
      testPassed = false;
      userAnswers = List.filled(widget.questions.length, -1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (testCompleted) {
      return Scaffold(
        backgroundColor: isDark ? Colors.grey[900] : Colors.teal[50],
        appBar: AppBar(
          backgroundColor: widget.levelColor,
          title: const Text(
            'Résultat du Test',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Center(
          child: SingleChildScrollView(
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
                  testPassed ? 'Félicitations !' : 'Test échoué',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Score : $score/${widget.questions.length}',
                  style: TextStyle(
                    fontSize: 24,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pourcentage : ${((score / widget.questions.length) * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: testPassed ? Colors.green : Colors.red,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  testPassed
                      ? 'Vous avez réussi le test ! Vous pouvez continuer avec le cours suivant.'
                      : 'Vous devez obtenir au moins 70% pour réussir. Réessayez !',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ),
                
                // Message d'encouragement pour les utilisateurs non connectés
                if (showUpgradeMessage && testPassed) ...[
                  const SizedBox(height: 32),
                  Container(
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
                        Icon(
                          Icons.emoji_events,
                          size: 60,
                          color: Colors.amber[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Félicitations ! 🎉',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Vous avez complété le niveau Amateur ! Vous avez maintenant les bases nécessaires pour progresser dans les cours avancés.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white.withOpacity(0.9),
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Connectez-vous pour accéder à tous les niveaux avancés et continuer votre apprentissage !',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.8),
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LoginScreen(
                                    toggleTheme: widget.toggleTheme ?? (bool isDark) {},
                                  ),
                                ),
                              );
                              
                              if (result == true && mounted) {
                                await _checkAuthStatus();
                                setState(() {
                                  showUpgradeMessage = false;
                                });
                                Navigator.pop(context, true);
                              }
                            },
                            icon: const Icon(Icons.login),
                            label: const Text(
                              'Se connecter pour continuer',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.purple[700],
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!testPassed)
                      ElevatedButton.icon(
                        onPressed: _restartTest,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Réessayer'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.levelColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    if (!testPassed) const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context, testPassed);
                      },
                      icon: Icon(testPassed ? Icons.check : Icons.arrow_back),
                      label: Text(testPassed ? 'Continuer' : 'Retour'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: testPassed ? Colors.green : Colors.grey,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    final question = widget.questions[currentQuestionIndex];
    final progress = (currentQuestionIndex + 1) / widget.questions.length;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.teal[50],
      appBar: AppBar(
        backgroundColor: widget.levelColor,
        title: Text(
          widget.courseTitle,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Barre de progression
          Container(
            padding: const EdgeInsets.all(16),
            color: isDark ? Colors.grey[800] : Colors.white,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Question ${currentQuestionIndex + 1}/${widget.questions.length}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    Text(
                      'Score actuel: $score',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(widget.levelColor),
                  minHeight: 8,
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
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: widget.levelColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: widget.levelColor.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      question['question'] as String,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Réponses
                  ...(question['answers'] as List<String>).asMap().entries.map((entry) {
                    final index = entry.key;
                    final answer = entry.value;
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
                                ? widget.levelColor.withOpacity(0.2)
                                : (isDark ? Colors.grey[800] : Colors.white),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? widget.levelColor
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
                                      ? widget.levelColor
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: isSelected
                                        ? widget.levelColor
                                        : Colors.grey,
                                    width: 2,
                                  ),
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check,
                                        size: 16,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  answer,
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
                  }),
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
            child: SafeArea(
              child: Row(
                children: [
                  if (currentQuestionIndex > 0)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _previousQuestion,
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Précédent'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  if (currentQuestionIndex > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: currentQuestionIndex == 0 ? 1 : 1,
                    child: ElevatedButton.icon(
                      onPressed: _nextQuestion,
                      icon: Icon(
                        currentQuestionIndex < widget.questions.length - 1
                            ? Icons.arrow_forward
                            : Icons.check,
                      ),
                      label: Text(
                        currentQuestionIndex < widget.questions.length - 1
                            ? 'Suivant'
                            : 'Terminer',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.levelColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
