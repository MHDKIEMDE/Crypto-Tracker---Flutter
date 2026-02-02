import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class CacheService {
  static const String _keyCryptos = 'cached_cryptos';
  static const String _keyCryptosTimestamp = 'cached_cryptos_timestamp';
  static const String _keyGlobalStats = 'cached_global_stats';
  static const String _keyGlobalStatsTimestamp = 'cached_global_stats_timestamp';
  
  // Durée de validité du cache (10 minutes) - augmentée pour réduire les requêtes réseau
  static const Duration _cacheValidity = Duration(minutes: 10);

  /// Sauvegarder les cryptos en cache
  static Future<void> saveCryptos(List<dynamic> cryptos) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCryptos, jsonEncode(cryptos));
    await prefs.setString(_keyCryptosTimestamp, DateTime.now().toIso8601String());
  }

  /// Charger les cryptos depuis le cache
  static Future<List<dynamic>?> loadCryptos() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedData = prefs.getString(_keyCryptos);
    final timestampStr = prefs.getString(_keyCryptosTimestamp);

    if (cachedData == null || timestampStr == null) {
      return null;
    }

    try {
      final timestamp = DateTime.parse(timestampStr);
      final now = DateTime.now();

      // Vérifier si le cache est encore valide
      if (now.difference(timestamp) > _cacheValidity) {
        return null; // Cache expiré
      }

      return jsonDecode(cachedData) as List;
    } catch (e) {
      return null;
    }
  }

  /// Vérifier si le cache des cryptos est valide
  static Future<bool> isCryptosCacheValid() async {
    final prefs = await SharedPreferences.getInstance();
    final timestampStr = prefs.getString(_keyCryptosTimestamp);

    if (timestampStr == null) return false;

    try {
      final timestamp = DateTime.parse(timestampStr);
      final now = DateTime.now();
      return now.difference(timestamp) <= _cacheValidity;
    } catch (e) {
      return false;
    }
  }

  /// Sauvegarder les stats globales en cache
  static Future<void> saveGlobalStats(Map<String, dynamic> stats) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyGlobalStats, jsonEncode(stats));
    await prefs.setString(_keyGlobalStatsTimestamp, DateTime.now().toIso8601String());
  }

  /// Charger les stats globales depuis le cache
  static Future<Map<String, dynamic>?> loadGlobalStats() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedData = prefs.getString(_keyGlobalStats);
    final timestampStr = prefs.getString(_keyGlobalStatsTimestamp);

    if (cachedData == null || timestampStr == null) {
      return null;
    }

    try {
      final timestamp = DateTime.parse(timestampStr);
      final now = DateTime.now();

      // Vérifier si le cache est encore valide
      if (now.difference(timestamp) > _cacheValidity) {
        return null; // Cache expiré
      }

      return jsonDecode(cachedData) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Vérifier si le cache des stats globales est valide
  static Future<bool> isGlobalStatsCacheValid() async {
    final prefs = await SharedPreferences.getInstance();
    final timestampStr = prefs.getString(_keyGlobalStatsTimestamp);

    if (timestampStr == null) return false;

    try {
      final timestamp = DateTime.parse(timestampStr);
      final now = DateTime.now();
      return now.difference(timestamp) <= _cacheValidity;
    } catch (e) {
      return false;
    }
  }

  /// Sauvegarder les détails d'une crypto en cache
  static Future<void> saveCryptoDetail(String cryptoId, Map<String, dynamic> detail) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'crypto_detail_$cryptoId';
    final timestampKey = 'crypto_detail_timestamp_$cryptoId';
    await prefs.setString(key, jsonEncode(detail));
    await prefs.setString(timestampKey, DateTime.now().toIso8601String());
  }

  /// Charger les détails d'une crypto depuis le cache
  static Future<Map<String, dynamic>?> loadCryptoDetail(String cryptoId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'crypto_detail_$cryptoId';
    final timestampKey = 'crypto_detail_timestamp_$cryptoId';
    
    final cachedData = prefs.getString(key);
    final timestampStr = prefs.getString(timestampKey);

    if (cachedData == null || timestampStr == null) {
      return null;
    }

    try {
      final timestamp = DateTime.parse(timestampStr);
      final now = DateTime.now();

      // Cache valide pendant 10 minutes pour les détails
      if (now.difference(timestamp) > const Duration(minutes: 10)) {
        return null;
      }

      return jsonDecode(cachedData) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Sauvegarder l'historique des prix en cache
  static Future<void> savePriceHistory(String cryptoId, String period, Map<String, dynamic> history) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'price_history_${cryptoId}_$period';
    final timestampKey = 'price_history_timestamp_${cryptoId}_$period';
    await prefs.setString(key, jsonEncode(history));
    await prefs.setString(timestampKey, DateTime.now().toIso8601String());
  }

  /// Charger l'historique des prix depuis le cache
  static Future<Map<String, dynamic>?> loadPriceHistory(String cryptoId, String period) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'price_history_${cryptoId}_$period';
    final timestampKey = 'price_history_timestamp_${cryptoId}_$period';
    
    final cachedData = prefs.getString(key);
    final timestampStr = prefs.getString(timestampKey);

    if (cachedData == null || timestampStr == null) {
      return null;
    }

    try {
      final timestamp = DateTime.parse(timestampStr);
      final now = DateTime.now();

      // Cache valide pendant 5 minutes pour l'historique
      if (now.difference(timestamp) > const Duration(minutes: 5)) {
        return null;
      }

      return jsonDecode(cachedData) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Nettoyer le cache
  static Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyCryptos);
    await prefs.remove(_keyCryptosTimestamp);
    await prefs.remove(_keyGlobalStats);
    await prefs.remove(_keyGlobalStatsTimestamp);
    
    // Nettoyer les clés de détails (on garde seulement les 20 dernières)
    final keys = prefs.getKeys();
    final detailKeys = keys.where((k) => k.startsWith('crypto_detail_')).toList();
    final historyKeys = keys.where((k) => k.startsWith('price_history_')).toList();
    
    // Supprimer les anciennes clés si trop nombreuses
    if (detailKeys.length > 20) {
      for (var key in detailKeys.skip(20)) {
        await prefs.remove(key);
        await prefs.remove('${key}_timestamp');
      }
    }
    
    if (historyKeys.length > 60) {
      for (var key in historyKeys.skip(60)) {
        await prefs.remove(key);
        await prefs.remove('${key}_timestamp');
      }
    }
  }
}
