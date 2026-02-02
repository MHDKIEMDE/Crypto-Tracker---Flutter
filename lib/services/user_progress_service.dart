import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

enum UserLevel {
  amateur,    // Niveau 0
  junior,     // Niveau 1
  intermediaire, // Niveau 2
  senior,      // Niveau 3
  expert,     // Niveau 4
  maitre,     // Niveau 5
}

class UserActivity {
  final String id;
  final String type; // 'course_completed', 'test_passed', 'level_unlocked', etc.
  final String title;
  final String description;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  UserActivity({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.timestamp,
    this.metadata,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'title': title,
    'description': description,
    'timestamp': timestamp.toIso8601String(),
    'metadata': metadata,
  };

  factory UserActivity.fromJson(Map<String, dynamic> json) => UserActivity(
    id: json['id'],
    type: json['type'],
    title: json['title'],
    description: json['description'],
    timestamp: DateTime.parse(json['timestamp']),
    metadata: json['metadata'],
  );
}

class UserProgressService {
  static const String _keyUserLevel = 'userLevel';
  static const String _keyUserXP = 'userXP';
  static const String _keyCompletedLevels = 'completedLevels';
  static const String _keyUserActivities = 'userActivities';
  static const String _keyTestResults = 'testResults';
  static const String _keyViewedCourses = 'viewedCourses';
  static const String _keyCourseTestResults = 'courseTestResults';
  static const String _keyCompletedCourses = 'completedCourses';

  // Obtenir le niveau actuel de l'utilisateur
  static Future<UserLevel> getUserLevel() async {
    final prefs = await SharedPreferences.getInstance();
    final levelIndex = prefs.getInt(_keyUserLevel) ?? 0;
    return UserLevel.values[levelIndex.clamp(0, UserLevel.values.length - 1)];
  }

  // Obtenir l'XP de l'utilisateur
  static Future<int> getUserXP() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyUserXP) ?? 0;
  }

  // Vérifier si un niveau est complété
  static Future<bool> isLevelCompleted(int levelIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getStringList(_keyCompletedLevels) ?? [];
    return completed.contains(levelIndex.toString());
  }

  // Marquer un niveau comme complété
  static Future<void> completeLevel(int levelIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getStringList(_keyCompletedLevels) ?? [];
    if (!completed.contains(levelIndex.toString())) {
      completed.add(levelIndex.toString());
      await prefs.setStringList(_keyCompletedLevels, completed);
      
      // Ajouter une activité
      await addActivity(UserActivity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: 'level_completed',
        title: 'Niveau complété',
        description: 'Vous avez complété le niveau ${_getLevelName(levelIndex)}',
        timestamp: DateTime.now(),
        metadata: {'levelIndex': levelIndex, 'levelName': _getLevelName(levelIndex)},
      ));
    }
  }

  // Vérifier si un niveau est débloqué
  static Future<bool> isLevelUnlocked(int levelIndex) async {
    if (levelIndex == 0) return true; // Le premier niveau est toujours débloqué
    
    // Pour débloquer un niveau, il faut avoir complété le niveau précédent
    return await isLevelCompleted(levelIndex - 1);
  }

  // Marquer un cours comme vu
  static Future<void> markCourseAsViewed(int levelIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final viewed = prefs.getStringList(_keyViewedCourses) ?? [];
    if (!viewed.contains(levelIndex.toString())) {
      viewed.add(levelIndex.toString());
      await prefs.setStringList(_keyViewedCourses, viewed);
      
      // Ajouter une activité
      await addActivity(UserActivity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: 'course_viewed',
        title: 'Cours consulté',
        description: 'Vous avez consulté le cours du niveau ${_getLevelName(levelIndex)}',
        timestamp: DateTime.now(),
        metadata: {'levelIndex': levelIndex, 'levelName': _getLevelName(levelIndex)},
      ));
    }
  }

  // Vérifier si un cours a été vu
  static Future<bool> isCourseViewed(int levelIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final viewed = prefs.getStringList(_keyViewedCourses) ?? [];
    return viewed.contains(levelIndex.toString());
  }

  // Passer un test de cours individuel
  static Future<bool> passCourseTest(int levelIndex, int courseIndex, int score, int totalQuestions) async {
    final prefs = await SharedPreferences.getInstance();
    final courseKey = '$levelIndex-$courseIndex';
    
    // Sauvegarder le résultat du test
    final testResults = prefs.getString(_keyCourseTestResults) ?? '{}';
    final results = Map<String, dynamic>.from(jsonDecode(testResults));
    results[courseKey] = {
      'score': score,
      'totalQuestions': totalQuestions,
      'passed': score >= (totalQuestions * 0.7), // 70% pour passer
      'timestamp': DateTime.now().toIso8601String(),
    };
    await prefs.setString(_keyCourseTestResults, jsonEncode(results));

    // Si le test est réussi (70% ou plus), marquer le cours comme complété
    final passed = score >= (totalQuestions * 0.7);
    if (passed) {
      await completeCourse(levelIndex, courseIndex);
      
      // Ajouter XP (moins que pour un niveau complet)
      final xpGained = 50;
      await addXP(xpGained);
      
      // Ajouter une activité
      await addActivity(UserActivity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: 'course_test_passed',
        title: 'Test de cours réussi',
        description: 'Vous avez réussi le test du cours avec $score/$totalQuestions',
        timestamp: DateTime.now(),
        metadata: {
          'levelIndex': levelIndex,
          'courseIndex': courseIndex,
          'score': score,
          'totalQuestions': totalQuestions,
        },
      ));
    } else {
      // Ajouter une activité pour l'échec
      await addActivity(UserActivity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: 'course_test_failed',
        title: 'Test de cours échoué',
        description: 'Vous avez échoué le test du cours avec $score/$totalQuestions. Réessayez !',
        timestamp: DateTime.now(),
        metadata: {
          'levelIndex': levelIndex,
          'courseIndex': courseIndex,
          'score': score,
          'totalQuestions': totalQuestions,
        },
      ));
    }

    return passed;
  }

  // Obtenir le résultat d'un test de cours
  static Future<Map<String, dynamic>?> getCourseTestResult(int levelIndex, int courseIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final testResults = prefs.getString(_keyCourseTestResults) ?? '{}';
    final results = Map<String, dynamic>.from(jsonDecode(testResults));
    final courseKey = '$levelIndex-$courseIndex';
    return results[courseKey] as Map<String, dynamic>?;
  }

  // Marquer un cours individuel comme complété
  static Future<void> completeCourse(int levelIndex, int courseIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getStringList(_keyCompletedCourses) ?? [];
    final courseKey = '$levelIndex-$courseIndex';
    if (!completed.contains(courseKey)) {
      completed.add(courseKey);
      await prefs.setStringList(_keyCompletedCourses, completed);
    }
  }

  // Vérifier si un cours individuel est complété
  static Future<bool> isCourseCompleted(int levelIndex, int courseIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getStringList(_keyCompletedCourses) ?? [];
    final courseKey = '$levelIndex-$courseIndex';
    return completed.contains(courseKey);
  }

  // Vérifier si tous les cours d'un niveau sont complétés
  static Future<bool> areAllCoursesCompleted(int levelIndex, int totalCourses) async {
    for (int i = 0; i < totalCourses; i++) {
      if (!await isCourseCompleted(levelIndex, i)) {
        return false;
      }
    }
    return true;
  }

  // Passer un test de niveau
  static Future<bool> passLevelTest(int levelIndex, int score, int totalQuestions) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Sauvegarder le résultat du test
    final testResults = prefs.getString(_keyTestResults) ?? '{}';
    final results = Map<String, dynamic>.from(jsonDecode(testResults));
    results[levelIndex.toString()] = {
      'score': score,
      'totalQuestions': totalQuestions,
      'passed': score >= (totalQuestions * 0.7), // 70% pour passer
      'timestamp': DateTime.now().toIso8601String(),
    };
    await prefs.setString(_keyTestResults, jsonEncode(results));

    // Si le test est réussi (70% ou plus), débloquer le niveau suivant
    final passed = score >= (totalQuestions * 0.7);
    if (passed) {
      await completeLevel(levelIndex);
      
      // Ajouter XP
      final xpGained = (levelIndex + 1) * 100;
      await addXP(xpGained);
      
      // Ajouter une activité
      await addActivity(UserActivity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: 'test_passed',
        title: 'Test réussi',
        description: 'Vous avez réussi le test du niveau ${_getLevelName(levelIndex)} avec $score/$totalQuestions',
        timestamp: DateTime.now(),
        metadata: {
          'levelIndex': levelIndex,
          'levelName': _getLevelName(levelIndex),
          'score': score,
          'totalQuestions': totalQuestions,
        },
      ));
    } else {
      // Ajouter une activité pour l'échec
      await addActivity(UserActivity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: 'test_failed',
        title: 'Test échoué',
        description: 'Vous avez échoué le test du niveau ${_getLevelName(levelIndex)} avec $score/$totalQuestions. Réessayez !',
        timestamp: DateTime.now(),
        metadata: {
          'levelIndex': levelIndex,
          'levelName': _getLevelName(levelIndex),
          'score': score,
          'totalQuestions': totalQuestions,
        },
      ));
    }

    return passed;
  }

  // Obtenir le résultat d'un test
  static Future<Map<String, dynamic>?> getTestResult(int levelIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final testResults = prefs.getString(_keyTestResults) ?? '{}';
    final results = Map<String, dynamic>.from(jsonDecode(testResults));
    return results[levelIndex.toString()] as Map<String, dynamic>?;
  }

  // Ajouter de l'XP
  static Future<void> addXP(int xp) async {
    final prefs = await SharedPreferences.getInstance();
    final currentXP = prefs.getInt(_keyUserXP) ?? 0;
    final newXP = currentXP + xp;
    await prefs.setInt(_keyUserXP, newXP);
    
    // Vérifier si on peut passer au niveau supérieur
    await _checkLevelUp(newXP);
  }

  // Vérifier et mettre à jour le niveau basé sur l'XP
  static Future<void> _checkLevelUp(int totalXP) async {
    final prefs = await SharedPreferences.getInstance();
    final currentLevelIndex = prefs.getInt(_keyUserLevel) ?? 0;
    
    // Calculer le niveau basé sur l'XP (1000 XP par niveau)
    int newLevelIndex = (totalXP / 1000).floor();
    newLevelIndex = newLevelIndex.clamp(0, UserLevel.values.length - 1);
    
    if (newLevelIndex > currentLevelIndex) {
      await prefs.setInt(_keyUserLevel, newLevelIndex);
      
      // Ajouter une activité
      await addActivity(UserActivity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: 'level_up',
        title: 'Niveau supérieur !',
        description: 'Félicitations ! Vous êtes maintenant ${_getLevelName(newLevelIndex)}',
        timestamp: DateTime.now(),
        metadata: {
          'oldLevel': _getLevelName(currentLevelIndex),
          'newLevel': _getLevelName(newLevelIndex),
          'levelIndex': newLevelIndex,
        },
      ));
    }
  }

  // Ajouter une activité
  static Future<void> addActivity(UserActivity activity) async {
    final prefs = await SharedPreferences.getInstance();
    final activitiesJson = prefs.getString(_keyUserActivities) ?? '[]';
    final activities = (jsonDecode(activitiesJson) as List)
        .map((e) => UserActivity.fromJson(e))
        .toList();
    
    activities.insert(0, activity); // Ajouter au début
    
    // Garder seulement les 100 dernières activités
    if (activities.length > 100) {
      activities.removeRange(100, activities.length);
    }
    
    final updatedJson = jsonEncode(activities.map((a) => a.toJson()).toList());
    await prefs.setString(_keyUserActivities, updatedJson);
  }

  // Obtenir toutes les activités
  static Future<List<UserActivity>> getUserActivities() async {
    final prefs = await SharedPreferences.getInstance();
    final activitiesJson = prefs.getString(_keyUserActivities) ?? '[]';
    final activities = (jsonDecode(activitiesJson) as List)
        .map((e) => UserActivity.fromJson(e))
        .toList();
    return activities;
  }

  // Obtenir les statistiques de l'utilisateur
  static Future<Map<String, dynamic>> getUserStats() async {
    final level = await getUserLevel();
    final xp = await getUserXP();
    final activities = await getUserActivities();
    final completed = await SharedPreferences.getInstance()
        .then((prefs) => prefs.getStringList(_keyCompletedLevels) ?? []);
    
    return {
      'level': level,
      'levelName': _getLevelName(level.index),
      'xp': xp,
      'xpForNextLevel': ((level.index + 1) * 1000) - xp,
      'totalActivities': activities.length,
      'completedLevels': completed.length,
      'totalLevels': UserLevel.values.length,
    };
  }

  static String _getLevelName(int index) {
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
}
