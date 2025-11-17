# Guide pour Ajouter des Prédictions

## Structure créée

### Fichiers créés

1. **services/auth_service.dart** - Service d'authentification
   - Gestion des comptes utilisateurs
   - Stockage local avec SharedPreferences
   - Méthodes: login, signup, logout, isLoggedIn

2. **models/crypto_prediction.dart** - Modèle de prédiction
   - Structure pour stocker les prédictions
   - Champs: id, name, symbol, currentPrice, predictedPrice, confidence, timeframe, reason, algorithmNote

3. **services/prediction_service.dart** - Service de gestion des prédictions
   - Sauvegarder/charger les prédictions
   - Méthodes: savePredictions, loadPredictions, addPrediction, removePrediction, updatePrediction

4. **screens/auth/login_screen.dart** - Page de connexion
5. **screens/auth/signup_screen.dart** - Page d'inscription
6. **screens/advice_screen.dart** - Page de conseils/prédictions (protégée)

## Comment ajouter vos prédictions

### Méthode 1: Via le code (pour tester)

Modifiez le fichier `screens/advice_screen.dart`, méthode `_loadPredictions()`:

```dart
Future<void> _loadPredictions() async {
  setState(() {
    isLoading = true;
  });

  // Option 1: Charger depuis le service (stockage local)
  final savedPredictions = await PredictionService.loadPredictions();
  
  // Option 2: Ajouter une nouvelle prédiction
  final newPrediction = CryptoPrediction(
    id: DateTime.now().millisecondsSinceEpoch.toString(),
    name: 'Bitcoin',
    symbol: 'BTC',
    currentPrice: 45000.0,
    predictedPrice: 52000.0,
    confidence: 85.0,
    timeframe: 'Cette semaine',
    reason: 'Votre raison basée sur l\'algorithme',
    dateAdded: DateTime.now(),
    algorithmNote: 'Note de votre algorithme',
  );
  
  await PredictionService.addPrediction(newPrediction);
  
  // Recharger
  final predictions = await PredictionService.loadPredictions();
  
  setState(() {
    this.predictions = predictions;
    isLoading = false;
  });
}
```

### Méthode 2: Via une API (recommandé pour production)

1. Créez un backend API qui expose vos prédictions
2. Modifiez `_loadPredictions()` pour appeler votre API:

```dart
Future<void> _loadPredictions() async {
  setState(() {
    isLoading = true;
  });

  try {
    final response = await http.get(
      Uri.parse('https://votre-api.com/predictions'),
    );
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        predictions = (data as List)
            .map((json) => CryptoPrediction.fromJson(json))
            .toList();
        isLoading = false;
      });
    }
  } catch (e) {
    // Gérer l'erreur
  }
}
```

### Méthode 3: Interface d'administration (pour plus tard)

Créez une page d'admin pour ajouter/modifier les prédictions directement depuis l'app.

## Structure d'une prédiction

```dart
CryptoPrediction(
  id: 'unique_id',                    // Identifiant unique
  name: 'Bitcoin',                    // Nom de la crypto
  symbol: 'BTC',                      // Symbole
  currentPrice: 45000.0,              // Prix actuel
  predictedPrice: 52000.0,            // Prix prédit
  confidence: 85.0,                   // Confiance (0-100)
  timeframe: 'Cette semaine',         // Période de prédiction
  reason: 'Raison de la prédiction', // Explication
  dateAdded: DateTime.now(),          // Date d'ajout
  algorithmNote: 'Note algo',         // Note de l'algorithme (optionnel)
)
```

## Intégration avec votre algorithme

1. **Créez un service pour votre algorithme** dans `services/algorithm_service.dart`
2. **Appelez votre algorithme** pour générer les prédictions
3. **Convertissez les résultats** en objets `CryptoPrediction`
4. **Sauvegardez** avec `PredictionService.savePredictions()`

## Fonctionnalités actuelles

✅ Système d'authentification complet
✅ Page de login/inscription
✅ Page de conseils protégée
✅ Affichage des prédictions avec:
   - Prix actuel vs prédit
   - Pourcentage de gain potentiel
   - Niveau de confiance
   - Raison de la prédiction
   - Note de l'algorithme
✅ Stockage local des prédictions
✅ Interface utilisateur moderne

## Prochaines étapes

1. Intégrer votre algorithme de prédiction
2. Créer une API backend (optionnel)
3. Ajouter des notifications pour nouvelles prédictions
4. Créer une page d'administration (optionnel)
5. Ajouter des statistiques de performance des prédictions

