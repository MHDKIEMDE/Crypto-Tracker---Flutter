# Structure de Refactorisation

Le fichier `main.dart` (2600 lignes) doit être divisé en plusieurs fichiers.

## Fichiers créés

✅ `models/crypto_item.dart` - Modèle CryptoItem

## Fichiers à créer

### 1. screens/splash_screen.dart
- Classe: `SplashScreen` (lignes 72-232)
- Import: `screens/crypto_tracker_page.dart`

### 2. screens/crypto_tracker_page.dart  
- Classes: `CryptoTrackerApp` (lignes 234-245) et `CryptoTrackerPage` (lignes 247-1162)
- Imports: `models/crypto_item.dart`, `widgets/crypto_card.dart`, `screens/crypto_detail_screen.dart`, `screens/education_screen.dart`

### 3. screens/crypto_detail_screen.dart
- Classe: `CryptoDetailScreen` (lignes 1334-1978)
- Imports: `models/crypto_item.dart`, `screens/exchanges_screen.dart`, `screens/education_screen.dart`, `package:fl_chart/fl_chart.dart`

### 4. screens/exchanges_screen.dart
- Classe: `ExchangesScreen` (lignes 1979-2401)
- Imports: `package:http/http.dart`

### 5. screens/education_screen.dart
- Classe: `EducationScreen` (lignes 2402-2576)
- Pas d'imports spéciaux

### 6. widgets/crypto_card.dart
- Classe: `CryptoCardWithPrice` (lignes 1163-1333)
- Imports: `models/crypto_item.dart`, `screens/crypto_detail_screen.dart`

## Nouveau main.dart

Le nouveau `main.dart` doit contenir uniquement:
- `MyApp` (lignes 11-70)
- Imports de tous les fichiers créés

