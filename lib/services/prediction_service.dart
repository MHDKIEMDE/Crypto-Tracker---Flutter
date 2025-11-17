import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/crypto_prediction.dart';

class PredictionService {
  static const String _keyPredictions = 'crypto_predictions';

  // Sauvegarder les prédictions
  static Future<void> savePredictions(List<CryptoPrediction> predictions) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = predictions.map((p) => p.toJson()).toList();
    await prefs.setString(_keyPredictions, jsonEncode(jsonList));
  }

  // Charger les prédictions
  static Future<List<CryptoPrediction>> loadPredictions() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyPredictions);
    
    if (jsonString == null) {
      return [];
    }

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => CryptoPrediction.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  // Ajouter une prédiction
  static Future<void> addPrediction(CryptoPrediction prediction) async {
    final predictions = await loadPredictions();
    predictions.add(prediction);
    await savePredictions(predictions);
  }

  // Supprimer une prédiction
  static Future<void> removePrediction(String id) async {
    final predictions = await loadPredictions();
    predictions.removeWhere((p) => p.id == id);
    await savePredictions(predictions);
  }

  // Mettre à jour une prédiction
  static Future<void> updatePrediction(CryptoPrediction prediction) async {
    final predictions = await loadPredictions();
    final index = predictions.indexWhere((p) => p.id == prediction.id);
    if (index != -1) {
      predictions[index] = prediction;
      await savePredictions(predictions);
    }
  }
}

