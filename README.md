# Crypto Tracker

Application Flutter de suivi des cryptomonnaies, avec statistiques globales, écran de détail complet, graphique d'historique des prix, favoris, section d'éducation et mini‑jeu de quiz pour évaluer le niveau de l'utilisateur avant d'investir.

## Fonctionnalités principales

- **Accueil – Top 100 cryptos**
  - Liste des 100 plus grosses cryptomonnaies (données CoinGecko).
  - Recherche par nom ou symbole.
  - Sélection de devise : USD, EUR, XOF (conversion côté app).
  - Actualisation manuelle des données.
  - Indication de la variation 24h en **vert (hausse)** ou **rouge (baisse)**.
  - Gestion des **favoris** persistants (stockés en local).

- **Sections “monnaies en hausse / en baisse”**
  - Bandeau horizontal affichant :
    - *Monnaies en hausse* (symboles + % en vert).
    - *Monnaies en baisse* (symboles + % en rouge).
  - Basé sur la variation 24h.

- **Écran de détail d’une crypto**
  - Prix actuel dans la devise sélectionnée.
  - Variation 24h en vert/rouge (badge ↑ / ↓).
  - Statistiques : market cap, volume 24h, offre en circulation, offre totale, plus haut/bas 24h.
  - **Graphique d’historique des prix** (7j, 30j, 365j) avec fl_chart.
    - Pour 365j : agrégation pour limiter le nombre de points et garder de bonnes performances.
    - Gestion du chargement, des erreurs et du cas “données indisponibles”.
  - Bouton pour voir les **plateformes d’échange** (écran Exchanges).
  - Description détaillée de la crypto (texte nettoyé, multi‑langue quand disponible).

- **Statistiques globales**
  - Écran dédié aux stats globales (market cap total, dominance, etc.), accessible depuis l’icône analytics dans l’AppBar.

- **Écran d’éducation**
  - Contenu pédagogique sur les bases des cryptos.
  - Glossaire des termes importants.
  - Cartes explicatives réutilisant le thème clair/sombre.

- **Jeu de quiz crypto**
  - Questions Vrai/Faux issues du glossaire.
  - **Questions mélangées aléatoirement** à chaque partie.
  - Le jeu **s’arrête dès la première erreur**.
  - Score calculé sur le nombre de questions réellement vues.
  - Message final qui indique le **niveau du joueur** :
    - prêt à se lancer (avec prudence),
    - niveau correct mais doit continuer à se former,
    - ou pas encore prêt (recommandation de relire le guide/glossaire).

- **Authentification & conseils**
  - Auth simple avec `SharedPreferences` (stockage local de l’état de connexion).
  - Écran “Conseils & prédictions” accessible seulement si l’utilisateur est connecté.

- **Thème clair/sombre**
  - Commutateur dans l’AppBar.
  - Préférence de thème persistée via `SharedPreferences`.

- **Monétisation (publicités)**
  - Intégration de base de `google_mobile_ads`.
  - Service `AdService` centralisé pour gérer l’initialisation et la création des bannières / interstitiels.
  - **Bannière** affichée en bas de la page d’accueil avec les IDs de test de Google.
  - Les vrais Ad Unit IDs doivent être configurés par le propriétaire du projet (ne jamais commiter des IDs sensibles en clair).

## Architecture du projet

- `lib/main.dart`
  - Entrée de l’application et configuration de `MyApp`.
  - Gestion du thème (clair/sombre) avec persistance.
  - `CryptoTrackerApp` / `CryptoTrackerPage` : page d’accueil (liste, filtres, sections vert/rouge, FAB info).
  - `CryptoDetailScreen` : détail d’une crypto et graphique d’historique.
  - `ExchangesScreen` : liste des plateformes d’échange.
  - Modèle `CryptoItem` importé depuis `lib/models/crypto_item.dart`.

- `lib/models/crypto_item.dart`
  - Modèle léger représentant une crypto dans la liste (id, rang, symbole, prix, market cap, variation 24h, couleur, isPositive).

- `lib/widgets/crypto_card.dart`
  - Widget `CryptoCardWithPrice` pour afficher une crypto dans la liste.
  - Affichage de la variation 24h en vert/rouge et gestion de l’icône favori.

- `lib/screens/education_screen.dart`
  - Écran éducatif avec onglets.
  - `QuizGame` : composant du jeu de quiz (logique améliorée : aléatoire, arrêt au premier échec, message de niveau).

- `lib/screens/global_stats_screen.dart`
  - Affichage détaillé des statistiques globales fournies par l’API CoinGecko.

- `lib/screens/advice_screen.dart`, `lib/screens/auth/login_screen.dart`, etc.
  - Écrans supplémentaires pour l’authentification et les conseils.

- `lib/services/auth_service.dart`
  - Gestion de l’état de connexion avec `SharedPreferences`.

- `lib/services/ad_service.dart`
  - Initialisation de `google_mobile_ads`.
  - Création des `BannerAd` et chargement des interstitiels (IDs de test par défaut).

## Dépendances principales

- `http` : appels HTTP vers l’API CoinGecko.
- `fl_chart` : graphique de prix.
- `shared_preferences` : persistance légère (thème, favoris, auth).
- `google_mobile_ads` : affichage de publicités (bannières/interstitiels).

## Installation & exécution

1. **Cloner le projet**

   ```bash
   git clone <url-du-repo>
   cd Crypto-Tracker
   ```

2. **Installer les dépendances Flutter**

   ```bash
   flutter pub get
   ```

3. **Lancer l’application**

   - Sur Android (recommandé pour tester les pubs) :

     ```bash
     flutter run
     ```

   - Sur Chrome (web) :

     ```bash
     flutter run -d chrome
     ```

4. **Générer les icônes de l’application** (logo)

   Le projet utilise `flutter_launcher_icons` avec `images/logo_.png`.

   ```bash
   flutter pub run flutter_launcher_icons:main
   ```

## Configuration des publicités

1. **Remplacer les IDs de test**
   - Dans `lib/services/ad_service.dart`, remplacer :

     ```dart
     BannerAd.testAdUnitId
     InterstitialAd.testAdUnitId
     ```

     par vos propres `adUnitId` fournis par AdMob / Google Ad Manager.

2. **Respecter les règles**
   - Vérifier les règles d’AdMob (nombre de pubs, placements, contenu adapté).
   - Ne jamais commiter vos IDs en clair dans un repo public.

## API CoinGecko

L’application consomme plusieurs endpoints CoinGecko :

- Liste des marchés :
  ```
  https://api.coingecko.com/api/v3/coins/markets
  ```
- Statistiques globales :
  ```
  https://api.coingecko.com/api/v3/global
  ```
- Détail d’une crypto :
  ```
  https://api.coingecko.com/api/v3/coins/{id}
  ```
- Historique des prix :
  ```
  https://api.coingecko.com/api/v3/coins/{id}/market_chart
  ```

Les appels gèrent les timeouts et les messages d’erreur utilisateur (problème de connexion, délai dépassé, etc.).

## Tests

Un test widget de base existe dans `test/widget_test.dart` (test de compteur généré par Flutter). Il peut être adapté plus tard pour tester des widgets spécifiques de l’app (cartes crypto, écran de détail, etc.).

## Notes et améliorations possibles

- Améliorer encore le responsive sur les petits écrans.
- Ajouter un filtre “Afficher seulement mes favoris” sur la page d’accueil.
- Ajouter plus de niveaux / catégories dans le quiz.
- Connecter d’autres APIs (on-chain, news, etc.).

