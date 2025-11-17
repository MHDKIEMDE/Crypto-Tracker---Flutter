# Guide de Refactorisation

Le fichier `main.dart` a été divisé en plusieurs fichiers pour une meilleure organisation :

## Structure des dossiers

```
lib/
├── main.dart (point d'entrée)
├── models/
│   └── crypto_item.dart
├── screens/
│   ├── splash_screen.dart
│   ├── crypto_tracker_page.dart
│   ├── crypto_detail_screen.dart
│   ├── exchanges_screen.dart
│   └── education_screen.dart
└── widgets/
    └── crypto_card.dart
```

## Fichiers à créer

1. **models/crypto_item.dart** - Modèle de données pour les cryptomonnaies
2. **screens/splash_screen.dart** - Écran de démarrage
3. **screens/crypto_tracker_page.dart** - Page principale avec liste des cryptos
4. **screens/crypto_detail_screen.dart** - Page de détails d'une crypto
5. **screens/exchanges_screen.dart** - Page des plateformes d'échange
6. **screens/education_screen.dart** - Page éducative
7. **widgets/crypto_card.dart** - Widget de carte crypto

## Imports nécessaires

Chaque fichier doit importer les dépendances nécessaires et les autres fichiers selon leurs dépendances.

