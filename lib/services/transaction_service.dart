import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/crypto_transaction.dart';

class TransactionService {
  static const String _transactionsKey = 'crypto_transactions';

  // Sauvegarder une transaction
  static Future<void> saveTransaction(CryptoTransaction transaction) async {
    final prefs = await SharedPreferences.getInstance();
    final transactions = await getAllTransactions();
    transactions.add(transaction);
    await _saveTransactions(transactions);
  }

  // Récupérer toutes les transactions
  static Future<List<CryptoTransaction>> getAllTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_transactionsKey);
    if (jsonString == null) {
      return [];
    }
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => CryptoTransaction.fromMap(json)).toList();
  }

  // Récupérer les transactions pour une crypto spécifique
  static Future<List<CryptoTransaction>> getTransactionsForCrypto(String cryptoId) async {
    final allTransactions = await getAllTransactions();
    return allTransactions.where((t) => t.cryptoId == cryptoId).toList();
  }

  // Calculer le prix moyen d'achat pour une crypto
  static Future<double?> getAveragePurchasePrice(String cryptoId) async {
    final transactions = await getTransactionsForCrypto(cryptoId);
    if (transactions.isEmpty) {
      return null;
    }

    double totalCost = 0;
    double totalQuantity = 0;

    for (var transaction in transactions) {
      totalCost += transaction.totalCost;
      totalQuantity += transaction.quantity;
    }

    if (totalQuantity == 0) {
      return null;
    }

    return totalCost / totalQuantity;
  }

  // Calculer la quantité totale possédée pour une crypto
  static Future<double> getTotalQuantity(String cryptoId) async {
    final transactions = await getTransactionsForCrypto(cryptoId);
    double total = 0.0;
    for (var transaction in transactions) {
      total += transaction.quantity;
    }
    return total;
  }

  // Calculer le coût total investi pour une crypto
  static Future<double> getTotalCost(String cryptoId) async {
    final transactions = await getTransactionsForCrypto(cryptoId);
    double total = 0.0;
    for (var transaction in transactions) {
      total += transaction.totalCost;
    }
    return total;
  }

  // Calculer le profit/perte pour une crypto (basé sur le prix actuel)
  static Future<Map<String, double>> getProfitLoss(String cryptoId, double currentPrice) async {
    final averagePrice = await getAveragePurchasePrice(cryptoId);
    final totalQuantity = await getTotalQuantity(cryptoId);
    final totalCost = await getTotalCost(cryptoId);

    if (averagePrice == null || totalQuantity == 0) {
      return {
        'profitLoss': 0.0,
        'profitLossPercent': 0.0,
        'currentValue': 0.0,
        'totalCost': 0.0,
      };
    }

    final currentValue = totalQuantity * currentPrice;
    final profitLoss = currentValue - totalCost;
    final profitLossPercent = ((currentPrice - averagePrice) / averagePrice) * 100;

    return {
      'profitLoss': profitLoss,
      'profitLossPercent': profitLossPercent,
      'currentValue': currentValue,
      'totalCost': totalCost,
      'averagePrice': averagePrice,
      'totalQuantity': totalQuantity,
    };
  }

  // Supprimer une transaction
  static Future<void> deleteTransaction(String transactionId) async {
    final transactions = await getAllTransactions();
    transactions.removeWhere((t) => t.id == transactionId);
    await _saveTransactions(transactions);
  }

  // Sauvegarder toutes les transactions
  static Future<void> _saveTransactions(List<CryptoTransaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = transactions.map((t) => t.toMap()).toList();
    await prefs.setString(_transactionsKey, jsonEncode(jsonList));
  }
}
