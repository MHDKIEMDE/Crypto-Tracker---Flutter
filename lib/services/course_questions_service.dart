class CourseQuestionsService {
  // Obtenir les questions de test pour un cours spécifique
  static List<Map<String, dynamic>> getCourseQuestions(int levelIndex, int courseIndex) {
    final allQuestions = {
      // Niveau 0 - Amateur
      '0-0': [ // Introduction aux Cryptomonnaies
        {
          'question': 'Qu\'est-ce qu\'une cryptomonnaie ?',
          'answers': [
            'Une monnaie numérique décentralisée',
            'Une monnaie physique',
            'Un type de carte bancaire',
            'Un système de paiement traditionnel',
          ],
          'correct': 0,
        },
        {
          'question': 'Comment fonctionne la blockchain ?',
          'answers': [
            'Comme un registre distribué et immuable',
            'Comme une base de données centrale',
            'Comme un serveur unique',
            'Comme un fichier Excel',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'un exchange de cryptomonnaies ?',
          'answers': [
            'Une plateforme pour acheter et vendre des cryptos',
            'Un portefeuille',
            'Une blockchain',
            'Une cryptomonnaie',
          ],
          'correct': 0,
        },
      ],
      '0-1': [ // Bitcoin et Ethereum
        {
          'question': 'Quand le Bitcoin a-t-il été créé ?',
          'answers': [
            '2009',
            '2010',
            '2008',
            '2011',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'un smart contract sur Ethereum ?',
          'answers': [
            'Un contrat auto-exécutable sur la blockchain',
            'Un contrat papier',
            'Un accord verbal',
            'Un type de Bitcoin',
          ],
          'correct': 0,
        },
        {
          'question': 'Quelle est la principale différence entre Bitcoin et Ethereum ?',
          'answers': [
            'Ethereum permet les smart contracts',
            'Bitcoin est plus récent',
            'Ethereum n\'a pas de blockchain',
            'Bitcoin est gratuit',
          ],
          'correct': 0,
        },
      ],
      '0-2': [ // Sécurité de Base
        {
          'question': 'Qu\'est-ce qu\'une clé privée ?',
          'answers': [
            'Un code secret pour accéder à vos cryptos',
            'Une clé publique',
            'Un mot de passe d\'exchange',
            'Une adresse de portefeuille',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'un portefeuille froid (cold wallet) ?',
          'answers': [
            'Un portefeuille non connecté à Internet',
            'Un portefeuille en ligne',
            'Un exchange',
            'Une application mobile',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que l\'authentification à deux facteurs (2FA) ?',
          'answers': [
            'Une double vérification de sécurité',
            'Deux mots de passe',
            'Deux comptes',
            'Deux exchanges',
          ],
          'correct': 0,
        },
      ],
      // Niveau 1 - Junior
      '1-0': [ // Analyse Technique de Base
        {
          'question': 'Qu\'est-ce qu\'un support en analyse technique ?',
          'answers': [
            'Un niveau où le prix rebondit souvent',
            'Un niveau où le prix casse',
            'Un indicateur technique',
            'Une moyenne mobile',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que le RSI (Relative Strength Index) ?',
          'answers': [
            'Un indicateur de momentum',
            'Un type de cryptomonnaie',
            'Un exchange',
            'Un portefeuille',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'une tendance haussière ?',
          'answers': [
            'Une série de sommets et creux croissants',
            'Une baisse continue',
            'Un mouvement latéral',
            'Une volatilité élevée',
          ],
          'correct': 0,
        },
      ],
      '1-1': [ // Types d'Ordres
        {
          'question': 'Qu\'est-ce qu\'un ordre stop-loss ?',
          'answers': [
            'Un ordre pour limiter les pertes',
            'Un ordre pour prendre des profits',
            'Un ordre au marché',
            'Un ordre limité',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'un ordre limité ?',
          'answers': [
            'Un ordre à un prix spécifique',
            'Un ordre au marché',
            'Un ordre stop-loss',
            'Un ordre take-profit',
          ],
          'correct': 0,
        },
        {
          'question': 'Quand utiliser un ordre au marché ?',
          'answers': [
            'Quand on veut exécuter immédiatement',
            'Quand on veut un prix spécifique',
            'Quand on veut limiter les pertes',
            'Quand on veut prendre des profits',
          ],
          'correct': 0,
        },
      ],
      '1-2': [ // Gestion du Risque
        {
          'question': 'Quelle est la règle du 1-2% en gestion du risque ?',
          'answers': [
            'Ne risquer que 1-2% du capital par trade',
            'Investir 1-2% de son capital',
            'Gagner 1-2% par jour',
            'Avoir 1-2 cryptos dans son portefeuille',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'un ratio risque/récompense de 1:2 ?',
          'answers': [
            'Risquer 1€ pour gagner 2€',
            'Risquer 2€ pour gagner 1€',
            'Avoir 1 crypto et 2 exchanges',
            'Investir 1€ et gagner 2€',
          ],
          'correct': 0,
        },
        {
          'question': 'Pourquoi la diversification est importante ?',
          'answers': [
            'Pour réduire le risque global',
            'Pour gagner plus d\'argent',
            'Pour trader plus vite',
            'Pour éviter les taxes',
          ],
          'correct': 0,
        },
      ],
      // Niveau 2 - Intermédiaire
      '2-0': [ // Indicateurs Techniques Avancés
        {
          'question': 'Qu\'est-ce que les Bollinger Bands ?',
          'answers': [
            'Des bandes de volatilité autour d\'une moyenne mobile',
            'Des indicateurs de volume',
            'Des patterns de chandeliers',
            'Des supports et résistances',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'un retracement de Fibonacci ?',
          'answers': [
            'Des niveaux de support/résistance basés sur des ratios mathématiques',
            'Un indicateur de momentum',
            'Un type de cryptomonnaie',
            'Un pattern de chandelier',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que l\'ADX ?',
          'answers': [
            'Un indicateur de force de tendance',
            'Un indicateur de volume',
            'Un pattern de chandelier',
            'Un type d\'ordre',
          ],
          'correct': 0,
        },
      ],
      '2-1': [ // Patterns de Chandeliers
        {
          'question': 'Qu\'est-ce qu\'un pattern haussier ?',
          'answers': [
            'Un pattern qui indique une hausse probable',
            'Un pattern qui indique une baisse probable',
            'Un pattern neutre',
            'Un indicateur de volume',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'un doji ?',
          'answers': [
            'Un chandelier indiquant l\'indécision',
            'Un pattern haussier',
            'Un pattern baissier',
            'Un indicateur technique',
          ],
          'correct': 0,
        },
        {
          'question': 'Pourquoi confirmer un pattern est important ?',
          'answers': [
            'Pour éviter les faux signaux',
            'Pour gagner plus d\'argent',
            'Pour trader plus vite',
            'Pour éviter les taxes',
          ],
          'correct': 0,
        },
      ],
      '2-2': [ // Stratégies de Trading
        {
          'question': 'Qu\'est-ce que le scalping ?',
          'answers': [
            'Trading de très court terme avec petits profits',
            'Trading à long terme',
            'Investissement passif',
            'Un type de cryptomonnaie',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que le swing trading ?',
          'answers': [
            'Trading sur plusieurs jours à semaines',
            'Trading de quelques secondes',
            'Investissement à long terme',
            'Un type d\'exchange',
          ],
          'correct': 0,
        },
        {
          'question': 'Comment choisir sa stratégie de trading ?',
          'answers': [
            'Selon son temps disponible et sa personnalité',
            'Selon le prix des cryptos',
            'Selon les recommandations d\'amis',
            'Selon la météo',
          ],
          'correct': 0,
        },
      ],
      // Niveau 3 - Senior
      '3-0': [ // Analyse Multi-Timeframe
        {
          'question': 'Pourquoi l\'analyse multi-timeframe est importante ?',
          'answers': [
            'Pour avoir une vue complète du marché',
            'Pour trader plus vite',
            'Pour gagner plus d\'argent',
            'Pour éviter les taxes',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'une tendance principale ?',
          'answers': [
            'La tendance sur le timeframe le plus long',
            'La tendance sur le timeframe le plus court',
            'Une tendance latérale',
            'Un indicateur technique',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'une divergence entre timeframes ?',
          'answers': [
            'Quand les signaux diffèrent entre timeframes',
            'Quand les prix sont identiques',
            'Quand les volumes sont identiques',
            'Quand les indicateurs sont identiques',
          ],
          'correct': 0,
        },
      ],
      '3-1': [ // Gestion Avancée des Positions
        {
          'question': 'Qu\'est-ce qu\'un trailing stop ?',
          'answers': [
            'Un stop-loss qui s\'ajuste automatiquement',
            'Un ordre limité',
            'Un ordre au marché',
            'Un take-profit',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que le pyramiding ?',
          'answers': [
            'Ajouter progressivement à une position gagnante',
            'Réduire une position',
            'Fermer une position',
            'Ouvrir plusieurs positions',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que le scaling in/out ?',
          'answers': [
            'Entrer/sortir progressivement d\'une position',
            'Ouvrir toutes les positions en même temps',
            'Fermer toutes les positions en même temps',
            'Un type d\'ordre',
          ],
          'correct': 0,
        },
      ],
      '3-2': [ // Analyse des Volumes
        {
          'question': 'Qu\'est-ce que le VWAP ?',
          'answers': [
            'Prix moyen pondéré par le volume',
            'Un indicateur de momentum',
            'Un type de support',
            'Une moyenne mobile simple',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que l\'OBV (On-Balance Volume) ?',
          'answers': [
            'Un indicateur basé sur le volume',
            'Un type de cryptomonnaie',
            'Un exchange',
            'Un portefeuille',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'une divergence volume/prix ?',
          'answers': [
            'Un signal d\'alerte important',
            'Une confirmation de tendance',
            'Un indicateur de support',
            'Un pattern de chandelier',
          ],
          'correct': 0,
        },
      ],
      // Niveau 4 - Expert
      '4-0': [ // DeFi Avancé
        {
          'question': 'Qu\'est-ce que le Yield Farming ?',
          'answers': [
            'Gagner des récompenses en fournissant de la liquidité',
            'Acheter des cryptos',
            'Vendre des cryptos',
            'Un type d\'exchange',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que l\'Impermanent Loss ?',
          'answers': [
            'Une perte potentielle en fournissant de la liquidité',
            'Une perte permanente',
            'Un gain garanti',
            'Un type de staking',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que le Liquidity Mining ?',
          'answers': [
            'Gagner des tokens en fournissant de la liquidité',
            'Extraire des cryptos',
            'Acheter des cryptos',
            'Vendre des cryptos',
          ],
          'correct': 0,
        },
      ],
      '4-1': [ // Arbitrage et Market Making
        {
          'question': 'Qu\'est-ce que l\'arbitrage entre exchanges ?',
          'answers': [
            'Acheter sur un exchange et vendre sur un autre',
            'Acheter et vendre sur le même exchange',
            'Un type de staking',
            'Un type de mining',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que l\'arbitrage triangulaire ?',
          'answers': [
            'Arbitrage entre trois paires de trading',
            'Arbitrage entre deux exchanges',
            'Un type de staking',
            'Un type de mining',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que le market making ?',
          'answers': [
            'Fournir de la liquidité en achetant et vendant',
            'Acheter seulement',
            'Vendre seulement',
            'Un type de staking',
          ],
          'correct': 0,
        },
      ],
      '4-2': [ // Analyse Fondamentale
        {
          'question': 'Qu\'est-ce qu\'un whitepaper ?',
          'answers': [
            'Un document détaillant un projet crypto',
            'Un type de cryptomonnaie',
            'Un exchange',
            'Un portefeuille',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que la tokenomics ?',
          'answers': [
            'L\'économie d\'un token',
            'Un type de cryptomonnaie',
            'Un exchange',
            'Un portefeuille',
          ],
          'correct': 0,
        },
        {
          'question': 'Pourquoi analyser l\'équipe d\'un projet est important ?',
          'answers': [
            'Pour évaluer la crédibilité du projet',
            'Pour gagner plus d\'argent',
            'Pour trader plus vite',
            'Pour éviter les taxes',
          ],
          'correct': 0,
        },
      ],
      // Niveau 5 - Maître
      '5-0': [ // Stratégies Institutionnelles
        {
          'question': 'Qu\'est-ce que le hedging en trading ?',
          'answers': [
            'Protéger un portefeuille contre les risques',
            'Acheter plus de cryptos',
            'Vendre toutes ses cryptos',
            'Un type de staking',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'une option en trading ?',
          'answers': [
            'Un contrat donnant le droit d\'acheter/vendre',
            'Un type de cryptomonnaie',
            'Un exchange',
            'Un portefeuille',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'une stratégie quantitative ?',
          'answers': [
            'Une stratégie basée sur des modèles mathématiques',
            'Une stratégie manuelle',
            'Un type de scalping',
            'Une analyse fondamentale',
          ],
          'correct': 0,
        },
      ],
      '5-1': [ // Création de Stratégies
        {
          'question': 'Qu\'est-ce que le backtesting ?',
          'answers': [
            'Tester une stratégie sur des données historiques',
            'Tester sur le marché réel',
            'Un type d\'analyse technique',
            'Un indicateur',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que l\'optimisation de paramètres ?',
          'answers': [
            'Ajuster les paramètres d\'une stratégie pour de meilleurs résultats',
            'Changer de stratégie',
            'Acheter plus de cryptos',
            'Vendre toutes ses positions',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce que le risque systémique ?',
          'answers': [
            'Un risque qui affecte tout le marché',
            'Un risque spécifique à une crypto',
            'Un risque de portefeuille',
            'Un risque d\'exchange',
          ],
          'correct': 0,
        },
      ],
      '5-2': [ // Mentorat et Leadership
        {
          'question': 'Pourquoi enseigner le trading est bénéfique ?',
          'answers': [
            'Pour renforcer ses propres connaissances',
            'Pour gagner de l\'argent',
            'Pour trader plus vite',
            'Pour éviter les taxes',
          ],
          'correct': 0,
        },
        {
          'question': 'Qu\'est-ce qu\'une communauté de traders ?',
          'answers': [
            'Un groupe de traders partageant connaissances et expériences',
            'Un exchange',
            'Un portefeuille',
            'Un type de cryptomonnaie',
          ],
          'correct': 0,
        },
        {
          'question': 'Pourquoi développer sa réputation est important ?',
          'answers': [
            'Pour établir sa crédibilité dans la communauté',
            'Pour gagner plus d\'argent',
            'Pour trader plus vite',
            'Pour éviter les taxes',
          ],
          'correct': 0,
        },
      ],
    };

    final courseKey = '$levelIndex-$courseIndex';
    return allQuestions[courseKey] ?? [];
  }
}
