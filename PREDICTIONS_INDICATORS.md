# Guide des Indicateurs pour les Prédictions Crypto

Ce document explique les différents indicateurs que vous pouvez utiliser pour générer des prédictions de hausse ou de baisse des cryptomonnaies.

## 📊 Indicateurs Techniques Disponibles via CoinGecko

### 1. **Données de Prix et Volume**

CoinGecko fournit ces données via l'API :
- `current_price` : Prix actuel
- `price_change_percentage_24h` : Variation sur 24h
- `price_change_percentage_7d` : Variation sur 7 jours
- `price_change_percentage_30d` : Variation sur 30 jours
- `total_volume` : Volume de trading 24h
- `high_24h` / `low_24h` : Plus haut/bas sur 24h
- `market_cap` : Capitalisation boursière
- `market_cap_change_percentage_24h` : Variation de la market cap

### 2. **Historique des Prix**

L'endpoint `/market_chart` fournit :
- Prix historiques (7j, 30j, 365j)
- Volumes historiques
- Permet de calculer des moyennes mobiles

## 🎯 Indicateurs à Calculer pour les Prédictions

### **1. Momentum (Momentum)**
```dart
// Calcul basique du momentum
double momentum = (prixActuel - prixIlYA7Jours) / prixIlYA7Jours * 100;

// Interprétation :
// momentum > 5% → Signal haussier
// momentum < -5% → Signal baissier
```

### **2. Volume Relatif**
```dart
// Comparer le volume actuel avec la moyenne
double volumeMoyen = calculerMoyenneVolume(derniers30jours);
double volumeRelatif = volumeActuel / volumeMoyen;

// Interprétation :
// volumeRelatif > 1.5 → Fort intérêt (hausse probable)
// volumeRelatif < 0.7 → Faible intérêt (baisse probable)
```

### **3. Support et Résistance**
```dart
// Identifier les niveaux de support/résistance
double support = trouverPlusBas(derniers30jours);
double resistance = trouverPlusHaut(derniers30jours);

// Interprétation :
// Si prixActuel proche du support → Potentiel rebond (hausse)
// Si prixActuel proche de la résistance → Potentiel correction (baisse)
```

### **4. Tendance (Trend)**
```dart
// Calculer la tendance sur différentes périodes
double tendance7j = (prixActuel - prixIlYA7Jours) / prixIlYA7Jours;
double tendance30j = (prixActuel - prixIlYA30Jours) / prixIlYA30Jours;

// Interprétation :
// tendance7j > 0 ET tendance30j > 0 → Tendance haussière forte
// tendance7j < 0 ET tendance30j < 0 → Tendance baissière forte
// Divergence → Possible retournement
```

### **5. RSI Simplifié (Relative Strength Index)**
```dart
// Calcul simplifié du RSI
List<double> variations = calculerVariations(derniers14jours);
double gainsMoyens = moyenne(variations.where((v) => v > 0));
double pertesMoyennes = moyenne(variations.where((v) => v < 0).map((v) => -v));
double rs = gainsMoyens / pertesMoyennes;
double rsi = 100 - (100 / (1 + rs));

// Interprétation :
// RSI > 70 → Survente (possible baisse)
// RSI < 30 → Sursous-achat (possible hausse)
// RSI entre 40-60 → Zone neutre
```

### **6. Volatilité**
```dart
// Calculer la volatilité
double ecartType = calculerEcartType(prixHistoriques);
double volatilite = (ecartType / prixMoyen) * 100;

// Interprétation :
// Volatilité élevée → Risque élevé, mouvements importants possibles
// Volatilité faible → Stabilité relative
```

### **7. Ratio Volume/Prix**
```dart
// Volume par rapport au prix
double ratioVolumePrix = volume24h / marketCap;

// Interprétation :
// Ratio élevé → Forte activité, possible mouvement de prix
// Ratio faible → Activité faible, stabilité
```

## 🔮 Algorithme de Prédiction Simple

Voici un exemple d'algorithme combinant plusieurs indicateurs :

```dart
class PredictionAlgorithm {
  // Score de -100 à +100
  // Positif = hausse probable, Négatif = baisse probable
  double calculatePredictionScore(CryptoData data) {
    double score = 0.0;
    
    // 1. Momentum (poids: 30%)
    double momentum = (data.priceChange24h + data.priceChange7d) / 2;
    score += momentum * 0.3;
    
    // 2. Volume (poids: 20%)
    double volumeScore = data.volumeRatio > 1.5 ? 20 : 
                        data.volumeRatio < 0.7 ? -20 : 0;
    score += volumeScore * 0.2;
    
    // 3. Position par rapport au support/résistance (poids: 25%)
    double supportDistance = (data.currentPrice - data.support) / data.support;
    double resistanceDistance = (data.resistance - data.currentPrice) / data.currentPrice;
    if (supportDistance < 0.05) score += 25; // Proche du support
    if (resistanceDistance < 0.05) score -= 25; // Proche de la résistance
    
    // 4. RSI (poids: 15%)
    if (data.rsi < 30) score += 15; // Sursous-achat
    if (data.rsi > 70) score -= 15; // Survente
    
    // 5. Tendance (poids: 10%)
    if (data.trend7d > 0 && data.trend30d > 0) score += 10;
    if (data.trend7d < 0 && data.trend30d < 0) score -= 10;
    
    return score.clamp(-100.0, 100.0);
  }
  
  CryptoPrediction generatePrediction(CryptoData data) {
    double score = calculatePredictionScore(data);
    double confidence = score.abs(); // Confiance basée sur la force du signal
    
    // Calculer le prix prédit
    double predictedChange = score / 10; // Convertir score en % de changement
    double predictedPrice = data.currentPrice * (1 + predictedChange / 100);
    
    String direction = score > 0 ? "hausse" : "baisse";
    String reason = _generateReason(data, score);
    
    return CryptoPrediction(
      id: data.id,
      name: data.name,
      symbol: data.symbol,
      currentPrice: data.currentPrice,
      predictedPrice: predictedPrice,
      confidence: confidence,
      timeframe: "Cette semaine",
      reason: reason,
      dateAdded: DateTime.now(),
      algorithmNote: "Score: ${score.toStringAsFixed(1)}",
    );
  }
  
  String _generateReason(CryptoData data, double score) {
    List<String> reasons = [];
    
    if (data.priceChange24h > 5) reasons.add("Momentum positif sur 24h");
    if (data.volumeRatio > 1.5) reasons.add("Volume de trading élevé");
    if (data.rsi < 30) reasons.add("Sursous-achat détecté");
    if (score > 50) reasons.add("Signaux techniques favorables");
    
    return reasons.join(". ") + ".";
  }
}
```

## 📈 Sources de Données Supplémentaires (Optionnel)

Pour améliorer les prédictions, vous pouvez intégrer :

1. **Sentiment du marché** : APIs comme CryptoPanic, Fear & Greed Index
2. **Données on-chain** : Glassnode, Santiment (nécessitent des clés API)
3. **Actualités** : CoinGecko a un endpoint `/news` (version Pro)
4. **Corrélations** : Analyser les corrélations avec BTC, ETH

## ⚠️ Avertissements Importants

1. **Les prédictions ne sont jamais garanties** - Les marchés crypto sont très volatils
2. **Toujours inclure un disclaimer** - "Investissez avec prudence"
3. **Ne pas donner de conseils financiers** - Présenter comme "analyse technique"
4. **Tester votre algorithme** - Comparer les prédictions avec les résultats réels

## 🚀 Prochaines Étapes

1. Créer un service `prediction_algorithm_service.dart`
2. Implémenter le calcul des indicateurs
3. Générer des prédictions automatiquement
4. Ajouter un système de suivi de performance
5. Améliorer l'algorithme basé sur les résultats
