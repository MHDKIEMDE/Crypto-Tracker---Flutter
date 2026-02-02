import 'package:flutter/material.dart';
import '../services/user_progress_service.dart';
import '../services/auth_service.dart';
import '../services/course_questions_service.dart';
import 'course_test_screen.dart';
import 'auth/login_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  final int levelIndex;
  final int courseIndex;
  final String levelName;
  final Map<String, dynamic> course;
  final Color levelColor;
  final Function(bool) toggleTheme;

  const CourseDetailScreen({
    super.key,
    required this.levelIndex,
    required this.courseIndex,
    required this.levelName,
    required this.course,
    required this.levelColor,
    required this.toggleTheme,
  });

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  bool _courseViewed = false;
  bool _courseCompleted = false;
  final ScrollController _scrollController = ScrollController();
  bool _showCompleteButton = false;
  bool _showTest = false;
  bool _isLoggedIn = false;
  bool _showUpgradeMessage = false;

  @override
  void initState() {
    super.initState();
    _checkCourseStatus();
    _checkAuthStatus();
    _scrollController.addListener(_onScroll);
  }

  Future<void> _checkAuthStatus() async {
    final loggedIn = await AuthService.isLoggedIn();
    setState(() {
      _isLoggedIn = loggedIn;
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Afficher le bouton "J'ai terminé" quand l'utilisateur a scrollé jusqu'en bas
    if (_scrollController.hasClients) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.position.pixels;
      final threshold = maxScroll * 0.8; // 80% du contenu

      if (currentScroll >= threshold && !_showCompleteButton) {
        setState(() {
          _showCompleteButton = true;
        });
      }
    }
  }

  Future<void> _checkCourseStatus() async {
    final viewed = await UserProgressService.isCourseViewed(widget.levelIndex);
    final completed = await UserProgressService.isCourseCompleted(widget.levelIndex, widget.courseIndex);
    setState(() {
      _courseViewed = viewed;
      _courseCompleted = completed;
      _showTest = viewed && !completed;
    });
  }

  Future<void> _markCourseAsCompleted() async {
    await UserProgressService.markCourseAsViewed(widget.levelIndex);
    setState(() {
      _courseViewed = true;
      _showTest = true;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cours consulté ! Vous pouvez maintenant passer le test.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _navigateToCourseTest() async {
    // Obtenir les questions pour ce cours spécifique
    final questions = _getCourseQuestions();
    
    if (questions.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Aucune question disponible pour ce cours.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CourseTestScreen(
          levelIndex: widget.levelIndex,
          courseIndex: widget.courseIndex,
          courseTitle: widget.course['title'] as String,
          questions: questions,
          levelColor: widget.levelColor,
          toggleTheme: widget.toggleTheme,
        ),
      ),
    );

    if (result == true && mounted) {
      await _checkCourseStatus();
      await _checkAuthStatus();
      
      // Vérifier si l'utilisateur non connecté a terminé le niveau Amateur
      if (!_isLoggedIn && widget.levelIndex == 0) {
        bool allCoursesCompleted = true;
        for (int i = 0; i < 3; i++) {
          final completed = await UserProgressService.isCourseCompleted(0, i);
          if (!completed) {
            allCoursesCompleted = false;
            break;
          }
        }
        if (allCoursesCompleted && mounted) {
          setState(() {
            _showUpgradeMessage = true;
          });
        }
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Félicitations ! Vous avez réussi le test du cours.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  List<Map<String, dynamic>> _getCourseQuestions() {
    return CourseQuestionsService.getCourseQuestions(widget.levelIndex, widget.courseIndex);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.teal[50],
      appBar: AppBar(
        backgroundColor: widget.levelColor,
        title: Text(
          'Cours : ${widget.levelName}',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // En-tête du cours
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [widget.levelColor, widget.levelColor.withOpacity(0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: widget.levelColor.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.school,
                          size: 60,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Niveau ${widget.levelIndex + 1} : ${widget.levelName}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Lisez attentivement tout le contenu avant de passer le test',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.9),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Contenu du cours
                  _buildCourseSection(
                    1,
                    widget.course,
                    widget.levelColor,
                    isDark,
                  ),

                  // Message d'encouragement pour les utilisateurs non connectés
                  if (_showUpgradeMessage) ...[
                    const SizedBox(height: 24),
                    _buildUpgradeMessage(isDark),
                  ],

                  const SizedBox(height: 100), // Espace pour le bouton flottant
                ],
              ),
            ),
          ),

          // Bouton flottant pour marquer le cours comme terminé
          if (_showCompleteButton || _courseViewed)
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
                child: _courseCompleted
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle, color: Colors.green, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Cours complété !',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                    : _courseViewed
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.check_circle, color: Colors.green, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Cours consulté',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: _navigateToCourseTest,
                                  icon: const Icon(Icons.quiz),
                                  label: const Text('Passer le test du cours'),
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
                          )
                        : SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _markCourseAsCompleted,
                              icon: const Icon(Icons.check_circle_outline),
                              label: const Text('J\'ai terminé le cours'),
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
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCourseSection(
    int sectionNumber,
    Map<String, dynamic> course,
    Color color,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          // En-tête de la section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      '$sectionNumber',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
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
                        course['title'] as String,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        course['description'] as String,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white70 : Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  course['icon'] as IconData,
                  color: color,
                  size: 32,
                ),
              ],
            ),
          ),

          // Contenu de la section
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Points clés :',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                ...(course['points'] as List<String>).map((point) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 6, right: 12),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            point,
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.5,
                              color: isDark ? Colors.white70 : Colors.black87,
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
    );
  }

  Widget _buildUpgradeMessage(bool isDark) {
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
          Icon(
            Icons.emoji_events,
            size: 60,
            color: Colors.amber[300],
          ),
          const SizedBox(height: 16),
          const Text(
            'Félicitations ! 🎉',
            style: TextStyle(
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
                      toggleTheme: widget.toggleTheme,
                    ),
                  ),
                );
                
                if (result == true && mounted) {
                  await _checkAuthStatus();
                  setState(() {
                    _showUpgradeMessage = false;
                  });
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
    );
  }
}
