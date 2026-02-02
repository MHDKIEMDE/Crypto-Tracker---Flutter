import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'advanced_courses_screen.dart';
import 'auth/login_screen.dart';

class EducationScreen extends StatefulWidget {
  final Function(bool)? toggleTheme;
  
  const EducationScreen({super.key, this.toggleTheme});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.teal[50],
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text(
          'Guide des Cryptomonnaies',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.school),
            tooltip: 'Cours avancés',
            onPressed: () async {
              final isLoggedIn = await AuthService.isLoggedIn();
              if (!mounted) return;
              if (isLoggedIn) {
                if (widget.toggleTheme != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdvancedCoursesScreen(
                        toggleTheme: widget.toggleTheme!,
                      ),
                    ),
                  );
                }
              } else {
                if (widget.toggleTheme != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LoginScreen(toggleTheme: widget.toggleTheme!),
                    ),
                  );
                }
              }
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Contenu'),
            Tab(text: 'Glossaire'),
            Tab(text: 'Quiz'),
            Tab(text: 'Sécurité'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildContentTab(isDark),
          _buildGlossaryTab(isDark),
          _buildQuizTab(isDark),
          _buildSecurityTab(isDark),
        ],
      ),
    );
  }

  Widget _buildContentTab(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAdvancedCoursesPromo(isDark, widget.toggleTheme),
          const SizedBox(height: 20),
          _buildEducationSection(
            context,
            'Qu\'est-ce qu\'une cryptomonnaie ?',
            'Une cryptomonnaie est une monnaie numérique décentralisée qui utilise la cryptographie pour sécuriser les transactions et contrôler la création de nouvelles unités. Contrairement aux monnaies traditionnelles (comme l\'euro ou le dollar), les cryptomonnaies ne sont pas contrôlées par une banque centrale ou un gouvernement.',
            Icons.currency_bitcoin,
            Colors.orange,
          ),
          const SizedBox(height: 20),
          _buildEducationSection(
            context,
            'Qu\'est-ce qu\'une Coin ?',
            'Une "coin" (pièce) est une cryptomonnaie qui fonctionne sur sa propre blockchain indépendante. Chaque coin a son propre réseau, sa propre technologie et ses propres règles. Exemples :\n\n• Bitcoin (BTC) - La première cryptomonnaie\n• Ethereum (ETH) - Plateforme pour applications décentralisées\n• Cardano (ADA) - Blockchain de troisième génération\n• Solana (SOL) - Blockchain haute performance',
            Icons.circle,
            Colors.blue,
          ),
          const SizedBox(height: 20),
          _buildEducationSection(
            context,
            'Qu\'est-ce qu\'un Token ?',
            'Un token est une cryptomonnaie qui fonctionne sur la blockchain d\'une autre cryptomonnaie. Les tokens utilisent l\'infrastructure existante plutôt que de créer leur propre blockchain. Exemples :\n\n• USDT (Tether) - Stablecoin sur Ethereum\n• USDC - Stablecoin sur plusieurs blockchains\n• Wrapped Bitcoin (WBTC) - Bitcoin sur Ethereum\n• Shiba Inu (SHIB) - Token sur Ethereum',
            Icons.token,
            Colors.purple,
          ),
          const SizedBox(height: 20),
          _buildEducationSection(
            context,
            'Comment fonctionne la blockchain ?',
            'La blockchain est un registre numérique distribué qui enregistre toutes les transactions de manière sécurisée et transparente. Chaque bloc contient des transactions validées, et une fois ajouté à la chaîne, il ne peut plus être modifié. Cette technologie garantit la sécurité et la traçabilité des transactions.',
            Icons.link,
            Colors.green,
          ),
          const SizedBox(height: 20),
          _buildEducationSection(
            context,
            'Comment acheter des cryptomonnaies ?',
            'Pour acheter des cryptomonnaies :\n\n1. Choisissez une plateforme d\'échange (Binance, Coinbase, Kraken, etc.)\n2. Créez un compte et vérifiez votre identité (KYC)\n3. Déposez des fonds (carte bancaire, virement)\n4. Achetez la cryptomonnaie de votre choix\n5. Transférez-la dans un portefeuille sécurisé si nécessaire',
            Icons.shopping_cart,
            Colors.teal,
          ),
          const SizedBox(height: 20),
          _buildEducationSection(
            context,
            'Comment stocker ses cryptomonnaies ?',
            'Il existe plusieurs types de portefeuilles :\n\n• Portefeuilles en ligne (hot wallets) - Faciles à utiliser mais moins sécurisés\n• Portefeuilles mobiles - Applications sur smartphone\n• Portefeuilles matériels (hardware wallets) - Les plus sécurisés, stockage hors ligne\n• Portefeuilles papier - Clés privées imprimées (très sécurisé mais fragile)',
            Icons.account_balance_wallet,
            Colors.indigo,
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.warning_amber,
                      color: Colors.orange,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Avertissement Important',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Investir dans les cryptomonnaies comporte des risques significatifs :\n\n• Volatilité élevée - Les prix peuvent varier rapidement\n• Pas de garantie - Vous pouvez perdre tout votre investissement\n• Risques de sécurité - Hacks, perte de clés privées\n• Réglementation - Les lois peuvent changer\n\nFaites toujours vos propres recherches (DYOR) et n\'investissez que ce que vous pouvez vous permettre de perdre.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.orange[900],
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildGlossaryTab(bool isDark) {
    final terms = [
      {
        'term': 'Swap',
        'definition':
            'Un swap est l\'échange d\'une cryptomonnaie contre une autre. Cela peut se faire sur une plateforme d\'échange centralisée (CEX) ou via un protocole décentralisé (DEX). Les swaps permettent de convertir rapidement vos cryptos sans passer par une monnaie fiat.',
        'icon': Icons.swap_horiz,
        'color': Colors.blue,
      },
      {
        'term': 'Holder',
        'definition':
            'Un holder (détenteur) est une personne qui achète et conserve des cryptomonnaies sur le long terme, sans les vendre rapidement. La stratégie "HODL" (Hold On for Dear Life) consiste à garder ses cryptos même en cas de baisse de prix, en croyant en leur valeur future.',
        'icon': Icons.trending_up,
        'color': Colors.green,
      },
      {
        'term': 'HODL',
        'definition':
            'HODL est un terme populaire dans la communauté crypto qui signifie "Hold On for Dear Life" (tenir bon). Il est né d\'une faute de frappe de "hold" et est devenu une stratégie d\'investissement : acheter et garder des cryptos à long terme sans se soucier des fluctuations à court terme.',
        'icon': Icons.lock,
        'color': Colors.orange,
      },
      {
        'term': 'FOMO',
        'definition':
            'FOMO signifie "Fear Of Missing Out" (peur de rater quelque chose). C\'est la peur de manquer une opportunité d\'investissement, souvent poussant les gens à acheter des cryptos au sommet du marché par peur de rater les gains.',
        'icon': Icons.pan_tool,
        'color': Colors.red,
      },
      {
        'term': 'FUD',
        'definition':
            'FUD signifie "Fear, Uncertainty, and Doubt" (peur, incertitude et doute). Ce sont des informations négatives ou des rumeurs qui peuvent faire baisser le prix d\'une cryptomonnaie. Les investisseurs expérimentés apprennent à distinguer le vrai FUD des vraies préoccupations.',
        'icon': Icons.warning,
        'color': Colors.amber,
      },
      {
        'term': 'DYOR',
        'definition':
            'DYOR signifie "Do Your Own Research" (faites vos propres recherches). C\'est un conseil important : ne jamais investir uniquement sur les conseils d\'autrui. Il faut toujours faire ses propres recherches avant d\'investir dans une cryptomonnaie.',
        'icon': Icons.search,
        'color': Colors.purple,
      },
      {
        'term': 'Whale',
        'definition':
            'Une whale (baleine) est un investisseur qui possède une très grande quantité de cryptomonnaies. Les whales peuvent influencer le marché par leurs transactions massives. Par exemple, quelqu\'un qui possède plus de 1000 BTC est considéré comme une whale.',
        'icon': Icons.water_drop,
        'color': Colors.cyan,
      },
      {
        'term': 'Bull Market',
        'definition':
            'Un bull market (marché haussier) est une période où les prix des cryptomonnaies montent de manière générale. Les investisseurs sont optimistes et confiants. Le terme "bull" vient de la façon dont un taureau attaque : de bas en haut.',
        'icon': Icons.trending_up,
        'color': Colors.green,
      },
      {
        'term': 'Bear Market',
        'definition':
            'Un bear market (marché baissier) est une période où les prix des cryptomonnaies baissent de manière générale. Les investisseurs sont pessimistes. Le terme "bear" vient de la façon dont un ours attaque : de haut en bas avec ses griffes.',
        'icon': Icons.trending_down,
        'color': Colors.red,
      },
      {
        'term': 'Staking',
        'definition':
            'Le staking consiste à verrouiller ses cryptomonnaies dans un portefeuille pour participer à la validation des transactions sur une blockchain (Proof of Stake). En échange, vous recevez des récompenses en cryptos. C\'est comme mettre de l\'argent sur un compte d\'épargne.',
        'icon': Icons.account_balance,
        'color': Colors.indigo,
      },
      {
        'term': 'Mining',
        'definition':
            'Le mining (minage) est le processus de validation des transactions et de création de nouveaux blocs sur une blockchain (Proof of Work). Les mineurs utilisent des ordinateurs puissants pour résoudre des problèmes mathématiques complexes et reçoivent des cryptos en récompense.',
        'icon': Icons.build,
        'color': Colors.blueGrey,
      },
      {
        'term': 'Gas Fee',
        'definition':
            'Les gas fees (frais de gaz) sont les frais payés pour effectuer des transactions sur une blockchain, notamment Ethereum. Ces frais récompensent les validateurs/miners. Les frais varient selon la congestion du réseau : plus le réseau est occupé, plus les frais sont élevés.',
        'icon': Icons.local_gas_station,
        'color': Colors.orange,
      },
      {
        'term': 'DeFi',
        'definition':
            'DeFi signifie "Decentralized Finance" (finance décentralisée). Ce sont des services financiers (prêts, emprunts, échanges) construits sur des blockchains, sans intermédiaires comme les banques. Les protocoles DeFi permettent d\'échanger, prêter et emprunter des cryptos de manière décentralisée.',
        'icon': Icons.account_balance,
        'color': Colors.teal,
      },
      {
        'term': 'NFT',
        'definition':
            'NFT signifie "Non-Fungible Token" (jeton non fongible). C\'est un actif numérique unique qui représente la propriété d\'un objet (art, musique, vidéo, etc.) sur la blockchain. Contrairement aux cryptos, chaque NFT est unique et ne peut pas être échangé de manière équivalente.',
        'icon': Icons.image,
        'color': Colors.pink,
      },
      {
        'term': 'Wallet',
        'definition':
            'Un wallet (portefeuille) est un outil qui stocke vos clés privées et publiques pour gérer vos cryptomonnaies. Il existe plusieurs types : hot wallets (connectés à internet), cold wallets (hors ligne, plus sécurisés), hardware wallets (appareils physiques), et paper wallets (clés imprimées).',
        'icon': Icons.account_balance_wallet,
        'color': Colors.amber,
      },
      {
        'term': 'Private Key',
        'definition':
            'Une private key (clé privée) est un code secret qui donne accès à vos cryptomonnaies. C\'est comme le mot de passe de votre compte bancaire, mais en beaucoup plus important : si vous perdez votre clé privée, vous perdez définitivement accès à vos cryptos. Ne la partagez JAMAIS.',
        'icon': Icons.vpn_key,
        'color': Colors.red,
      },
      {
        'term': 'Public Key',
        'definition':
            'Une public key (clé publique) est une adresse que vous pouvez partager pour recevoir des cryptomonnaies. C\'est comme votre numéro de compte bancaire : les gens peuvent vous envoyer de l\'argent, mais ne peuvent pas retirer vos fonds. Elle est dérivée de votre clé privée.',
        'icon': Icons.public,
        'color': Colors.blue,
      },
      {
        'term': 'Exchange',
        'definition':
            'Un exchange (plateforme d\'échange) est une plateforme où vous pouvez acheter, vendre et échanger des cryptomonnaies. Il existe des exchanges centralisés (CEX) comme Binance ou Coinbase, et des exchanges décentralisés (DEX) qui fonctionnent sans intermédiaire.',
        'icon': Icons.swap_horiz,
        'color': Colors.green,
      },
      {
        'term': 'Market Cap',
        'definition':
            'Le market cap (capitalisation boursière) est la valeur totale d\'une cryptomonnaie. Il se calcule en multipliant le prix actuel par le nombre total de pièces en circulation. Par exemple, si 1 BTC = 50 000\$ et qu\'il y a 19 millions de BTC, le market cap est de 950 milliards de dollars.',
        'icon': Icons.attach_money,
        'color': Colors.green,
      },
      {
        'term': 'Volatility',
        'definition':
            'La volatilité mesure la rapidité et l\'ampleur des variations de prix. Les cryptomonnaies sont très volatiles : leurs prix peuvent monter ou descendre de 10-20% en une seule journée. C\'est à la fois une opportunité (gains rapides) et un risque (pertes rapides).',
        'icon': Icons.show_chart,
        'color': Colors.orange,
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: terms.length,
      itemBuilder: (context, index) {
        final term = terms[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[800] : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.teal.withOpacity(0.1), blurRadius: 10),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (term['color'] as Color).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      term['icon'] as IconData,
                      color: term['color'] as Color,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      term['term'] as String,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.teal,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                term['definition'] as String,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white70 : Colors.teal[800],
                  height: 1.6,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuizTab(bool isDark) {
    return QuizGame(isDark: isDark);
  }

  Widget _buildEducationSection(
    BuildContext context,
    String title,
    String content,
    IconData icon,
    Color color,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.teal.withOpacity(0.1), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.teal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white70 : Colors.teal[800],
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityTab(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.red.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Column(
              children: [
                Icon(Icons.security, size: 48, color: Colors.red[700]),
                const SizedBox(height: 12),
                Text(
                  'Sécurité des Cryptomonnaies',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Protégez vos cryptomonnaies avec ces conseils essentiels',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Phishing
          _buildSecuritySection(
            context,
            '🛡️ Protection contre le Phishing',
            'Le phishing est une technique utilisée par les escrocs pour voler vos informations personnelles et vos cryptomonnaies.',
            [
              'Vérifiez toujours l\'URL du site web avant de vous connecter',
              'Ne cliquez jamais sur des liens suspects dans vos emails',
              'Les vraies plateformes ne vous demanderont JAMAIS vos clés privées',
              'Méfiez-vous des offres "trop belles pour être vraies"',
              'Utilisez des signets (favoris) pour accéder aux sites officiels',
              'Vérifiez l\'adresse email de l\'expéditeur',
            ],
            '⚠️ Règle d\'or : Si quelque chose semble suspect, c\'est probablement une arnaque !',
            Colors.red,
            Icons.warning,
          ),
          const SizedBox(height: 20),
          // Wallets
          _buildSecuritySection(
            context,
            '💼 Sécurité des Wallets',
            'Un wallet (portefeuille) est l\'endroit où vous stockez vos cryptomonnaies. Il existe différents types avec différents niveaux de sécurité.',
            [
              'Hot Wallet (en ligne) : Pratique mais moins sécurisé',
              'Cold Wallet (hors ligne) : Plus sécurisé, idéal pour de gros montants',
              'Ne partagez JAMAIS votre phrase de récupération (seed phrase)',
              'Stockez votre phrase de récupération dans un endroit sûr et secret',
              'Utilisez des wallets officiels et vérifiés',
              'Activez l\'authentification à deux facteurs (2FA)',
              'Vérifiez régulièrement vos transactions',
            ],
            '💡 Pour de gros montants, utilisez un hardware wallet (Ledger, Trezor)',
            Colors.blue,
            Icons.account_balance_wallet,
          ),
          const SizedBox(height: 20),
          // 2FA
          _buildSecuritySection(
            context,
            '🔐 Authentification à Deux Facteurs (2FA)',
            'La 2FA ajoute une couche de sécurité supplémentaire à vos comptes en ligne.',
            [
              'Activez la 2FA sur tous vos comptes crypto',
              'Utilisez une application d\'authentification (Google Authenticator, Authy)',
              'Évitez la 2FA par SMS si possible (moins sécurisé)',
              'Gardez vos codes de récupération en sécurité',
              'Ne partagez jamais vos codes 2FA',
              'Vérifiez que la 2FA est activée après chaque connexion',
            ],
            '💡 La 2FA est comme une deuxième serrure sur votre porte : elle rend le vol beaucoup plus difficile !',
            Colors.green,
            Icons.lock,
          ),
          const SizedBox(height: 20),
          // Bonnes pratiques générales
          _buildSecuritySection(
            context,
            '✅ Bonnes Pratiques Générales',
            'Adoptez ces habitudes pour protéger vos cryptomonnaies au quotidien.',
            [
              'Utilisez des mots de passe forts et uniques',
              'Activez les notifications pour vos transactions',
              'Vérifiez l\'adresse de réception avant chaque envoi',
              'Ne stockez pas toutes vos cryptos au même endroit',
              'Faites des sauvegardes régulières de vos wallets',
              'Mettez à jour régulièrement vos applications',
              'Éduquez-vous continuellement sur les nouvelles arnaques',
            ],
            '💡 La meilleure sécurité est la prévention. Restez informé !',
            Colors.teal,
            Icons.check_circle,
          ),
          const SizedBox(height: 20),
          // Signes d'alerte
          _buildSecuritySection(
            context,
            '🚨 Signes d\'Alerte',
            'Reconnaissez ces signes pour éviter les arnaques.',
            [
              'Demande de clés privées ou phrase de récupération',
              'Offres de "doublement" de vos cryptos',
              'Pression pour agir rapidement',
              'Promesses de gains garantis',
              'Demande de paiement en cryptos pour "débloquer" un prix',
              'Sites web avec des fautes d\'orthographe',
              'URLs qui ressemblent mais ne sont pas les vraies',
            ],
            '⚠️ En cas de doute, arrêtez tout et vérifiez auprès de sources officielles !',
            Colors.orange,
            Icons.error,
          ),
          const SizedBox(height: 20),
          // Ressources
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.blue.withOpacity(0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.library_books, color: Colors.blue[700]),
                    const SizedBox(width: 8),
                    Text(
                      'Ressources Utiles',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[700],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildResourceItem(
                  'Site officiel CoinGecko',
                  'Pour vérifier les prix et informations',
                  Icons.verified,
                ),
                const SizedBox(height: 12),
                _buildResourceItem(
                  'Communautés crypto',
                  'Reddit, Discord pour poser des questions',
                  Icons.people,
                ),
                const SizedBox(height: 12),
                _buildResourceItem(
                  'Applications 2FA recommandées',
                  'Google Authenticator, Authy, Microsoft Authenticator',
                  Icons.security,
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSecuritySection(
    BuildContext context,
    String title,
    String description,
    List<String> tips,
    String note,
    Color color,
    IconData icon,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white70 : Colors.grey[800],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Conseils pratiques :',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 12),
            ...tips.map((tip) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 20,
                      color: color,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tip,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white70 : Colors.grey[800],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: color.withOpacity(0.3),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    size: 20,
                    color: color,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      note,
                      style: TextStyle(
                        fontSize: 13,
                        color: color,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResourceItem(String title, String description, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.blue[700]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[700],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.blue[900],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAdvancedCoursesPromo(bool isDark, Function(bool)? toggleTheme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple[700]!, Colors.purple[400]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.school, size: 40, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cours Avancés',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Accédez à des cours approfondis sur le trading, la DeFi, les NFT et plus encore',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.lock, size: 18, color: Colors.white.withOpacity(0.9)),
              const SizedBox(width: 6),
              Text(
                'Connexion requise',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.9),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () async {
              final isLoggedIn = await AuthService.isLoggedIn();
              if (!mounted) return;
              if (isLoggedIn) {
                if (toggleTheme != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdvancedCoursesScreen(
                        toggleTheme: toggleTheme,
                      ),
                    ),
                  );
                }
              } else {
                if (toggleTheme != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LoginScreen(toggleTheme: toggleTheme!),
                    ),
                  );
                }
              }
            },
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Accéder aux cours'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.purple[700],
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class QuizGame extends StatefulWidget {
  final bool isDark;

  const QuizGame({super.key, required this.isDark});

  @override
  State<QuizGame> createState() => _QuizGameState();
}

class _QuizGameState extends State<QuizGame> {
  int currentQuestionIndex = 0;
  int score = 0;
  bool? selectedAnswer;
  bool showResult = false;
  bool quizFinished = false;
  bool hasFailed = false;

  final List<Map<String, dynamic>> questions = [
    {
      'question':
          'Un swap permet d\'échanger une cryptomonnaie contre une autre.',
      'answer': true,
      'explanation':
          'Correct ! Un swap est l\'échange d\'une cryptomonnaie contre une autre, que ce soit sur un exchange centralisé ou décentralisé.',
    },
    {
      'question':
          'Un holder est une personne qui vend rapidement ses cryptomonnaies.',
      'answer': false,
      'explanation':
          'Faux ! Un holder est une personne qui conserve ses cryptomonnaies sur le long terme, sans les vendre rapidement.',
    },
    {
      'question':
          'HODL signifie "Hold On for Dear Life" et est une stratégie d\'investissement à long terme.',
      'answer': true,
      'explanation':
          'Correct ! HODL est une stratégie populaire qui consiste à garder ses cryptos à long terme, même en cas de baisse de prix.',
    },
    {
      'question':
          'FOMO signifie "Fear Of Missing Out" et pousse souvent à acheter au sommet du marché.',
      'answer': true,
      'explanation':
          'Correct ! Le FOMO peut pousser les investisseurs à prendre de mauvaises décisions en achetant au sommet par peur de rater les gains.',
    },
    {
      'question':
          'DYOR signifie "Do Your Own Research" et est un conseil important avant d\'investir.',
      'answer': true,
      'explanation':
          'Correct ! Il est toujours important de faire ses propres recherches avant d\'investir dans une cryptomonnaie.',
    },
    {
      'question':
          'Une whale est un petit investisseur qui possède peu de cryptomonnaies.',
      'answer': false,
      'explanation':
          'Faux ! Une whale est un investisseur qui possède une très grande quantité de cryptomonnaies et peut influencer le marché.',
    },
    {
      'question':
          'Un bull market est une période où les prix des cryptomonnaies montent.',
      'answer': true,
      'explanation':
          'Correct ! Un bull market (marché haussier) est caractérisé par une hausse générale des prix et un sentiment optimiste.',
    },
    {
      'question':
          'Le staking permet de gagner des récompenses en verrouillant ses cryptomonnaies.',
      'answer': true,
      'explanation':
          'Correct ! Le staking consiste à verrouiller ses cryptos pour participer à la validation des transactions et recevoir des récompenses.',
    },
    {
      'question':
          'Les gas fees sont les frais payés pour effectuer des transactions sur une blockchain.',
      'answer': true,
      'explanation':
          'Correct ! Les gas fees récompensent les validateurs/miners pour le traitement des transactions sur la blockchain.',
    },
    {
      'question':
          'Un NFT peut être échangé de manière équivalente comme une cryptomonnaie.',
      'answer': false,
      'explanation':
          'Faux ! Chaque NFT est unique et non fongible, contrairement aux cryptomonnaies qui sont fongibles (interchangeables).',
    },
    {
      'question':
          'Il est sécurisé de partager sa clé privée avec d\'autres personnes.',
      'answer': false,
      'explanation':
          'Faux ! Ne partagez JAMAIS votre clé privée. C\'est comme donner le mot de passe de votre compte bancaire. Si vous la perdez ou la partagez, vous perdez définitivement accès à vos cryptos.',
    },
    {
      'question':
          'DeFi signifie "Decentralized Finance" et permet des services financiers sans intermédiaires.',
      'answer': true,
      'explanation':
          'Correct ! La DeFi permet d\'échanger, prêter et emprunter des cryptos de manière décentralisée, sans banques.',
    },
    {
      'question':
          'Le market cap se calcule en multipliant le prix par le nombre total de pièces en circulation.',
      'answer': true,
      'explanation':
          'Correct ! Le market cap = prix actuel × nombre total de pièces en circulation.',
    },
    {
      'question': 'Les cryptomonnaies ont une volatilité faible et stable.',
      'answer': false,
      'explanation':
          'Faux ! Les cryptomonnaies sont très volatiles. Leurs prix peuvent varier de 10-20% en une seule journée.',
    },
    {
      'question':
          'Un exchange décentralisé (DEX) fonctionne sans intermédiaire.',
      'answer': true,
      'explanation':
          'Correct ! Les DEX permettent d\'échanger des cryptos directement entre utilisateurs, sans plateforme centralisée.',
    },
  ];

  @override
  void initState() {
    super.initState();
    questions.shuffle();
  }

  void _selectAnswer(bool answer) {
    if (showResult || quizFinished) return;

    setState(() {
      selectedAnswer = answer;
      showResult = true;

      if (answer == questions[currentQuestionIndex]['answer']) {
        score++;
      } else {
        hasFailed = true;
        quizFinished = true;
      }
    });
  }

  void _nextQuestion() {
    if (quizFinished) return;

    if (currentQuestionIndex < questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
        selectedAnswer = null;
        showResult = false;
      });
    } else {
      setState(() {
        quizFinished = true;
      });
    }
  }

  void _restartQuiz() {
    setState(() {
      currentQuestionIndex = 0;
      score = 0;
      selectedAnswer = null;
      showResult = false;
      quizFinished = false;
      hasFailed = false;
      questions.shuffle();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (quizFinished) {
      final questionsSeen = hasFailed
          ? currentQuestionIndex + 1
          : questions.length;
      final percentage = (score / questionsSeen * 100).round();
      String message;
      Color messageColor;

      if (!hasFailed && percentage >= 80) {
        message =
            'Excellent ! 🎉\nVous êtes prêt à vous lancer dans la crypto (avec prudence bien sûr).';
        messageColor = Colors.green;
      } else if (!hasFailed && percentage >= 60) {
        message =
            'Bon niveau ! 👍\nVous pouvez commencer doucement, mais continuez à vous former.';
        messageColor = Colors.blue;
      } else if (hasFailed && percentage >= 50) {
        message =
            'Pas mal, mais il reste des notions à consolider. 📚\nEncore un peu de formation avant de vous lancer.';
        messageColor = Colors.orange;
      } else {
        message =
            'Attention 🚨\nVous n\'êtes pas encore prêt à vous lancer. Relisez bien le guide et le glossaire avant d\'investir.';
        messageColor = Colors.red;
      }

      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: widget.isDark ? Colors.grey[800] : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.teal.withOpacity(0.2),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(Icons.emoji_events, size: 80, color: messageColor),
                    const SizedBox(height: 20),
                    Text(
                      'Quiz Terminé !',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: widget.isDark ? Colors.white : Colors.teal,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Score: $score / $questionsSeen',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: messageColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${percentage}% de bonnes réponses',
                      style: TextStyle(
                        fontSize: 18,
                        color: widget.isDark
                            ? Colors.white70
                            : Colors.teal[700],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: messageColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        message,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: messageColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton.icon(
                      onPressed: _restartQuiz,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Recommencer le Quiz'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final question = questions[currentQuestionIndex];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progression
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: widget.isDark ? Colors.grey[800] : Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Question ${currentQuestionIndex + 1} / ${questions.length}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: widget.isDark ? Colors.white : Colors.teal,
                      ),
                    ),
                    Text(
                      'Score: $score',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: (currentQuestionIndex + 1) / questions.length,
                  backgroundColor: Colors.grey[300],
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.teal),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          // Question
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: widget.isDark ? Colors.grey[800] : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.teal.withOpacity(0.1), blurRadius: 10),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.teal.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.quiz,
                        color: Colors.teal,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        question['question'] as String,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: widget.isDark ? Colors.white : Colors.teal,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          // Boutons Vrai/Faux
          Row(
            children: [
              Expanded(
                child: _buildAnswerButton(
                  'Vrai',
                  true,
                  Icons.check_circle,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildAnswerButton(
                  'Faux',
                  false,
                  Icons.cancel,
                  Colors.red,
                ),
              ),
            ],
          ),
          // Résultat
          if (showResult) ...[
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color:
                    (selectedAnswer == question['answer']
                            ? Colors.green
                            : Colors.red)
                        .withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selectedAnswer == question['answer']
                      ? Colors.green
                      : Colors.red,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        selectedAnswer == question['answer']
                            ? Icons.check_circle
                            : Icons.cancel,
                        color: selectedAnswer == question['answer']
                            ? Colors.green
                            : Colors.red,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          selectedAnswer == question['answer']
                              ? 'Correct ! 🎉'
                              : 'Incorrect ! ❌',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: selectedAnswer == question['answer']
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    question['explanation'] as String,
                    style: TextStyle(
                      fontSize: 14,
                      color: widget.isDark ? Colors.white70 : Colors.teal[800],
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _nextQuestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  currentQuestionIndex < questions.length - 1
                      ? 'Question Suivante'
                      : 'Voir les Résultats',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAnswerButton(
    String label,
    bool value,
    IconData icon,
    Color color,
  ) {
    final isSelected = selectedAnswer == value;
    final question = questions[currentQuestionIndex];
    final isCorrect = value == question['answer'];
    final showColor = showResult && isSelected;

    return ElevatedButton(
      onPressed: () => _selectAnswer(value),
      style: ElevatedButton.styleFrom(
        backgroundColor: showColor
            ? (isCorrect ? Colors.green : Colors.red)
            : (isSelected ? color.withOpacity(0.2) : Colors.white),
        foregroundColor: showColor
            ? Colors.white
            : (isSelected ? color : Colors.teal),
        padding: const EdgeInsets.symmetric(vertical: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: showColor
                ? (isCorrect ? Colors.green : Colors.red)
                : (isSelected ? color : Colors.teal),
            width: 2,
          ),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityTab(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.red.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Column(
              children: [
                Icon(Icons.security, size: 48, color: Colors.red[700]),
                const SizedBox(height: 12),
                Text(
                  'Sécurité des Cryptomonnaies',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Protégez vos cryptomonnaies avec ces conseils essentiels',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Phishing
          _buildSecuritySection(
            context,
            '🛡️ Protection contre le Phishing',
            'Le phishing est une technique utilisée par les escrocs pour voler vos informations personnelles et vos cryptomonnaies.',
            [
              'Vérifiez toujours l\'URL du site web avant de vous connecter',
              'Ne cliquez jamais sur des liens suspects dans vos emails',
              'Les vraies plateformes ne vous demanderont JAMAIS vos clés privées',
              'Méfiez-vous des offres "trop belles pour être vraies"',
              'Utilisez des signets (favoris) pour accéder aux sites officiels',
              'Vérifiez l\'adresse email de l\'expéditeur',
            ],
            '⚠️ Règle d\'or : Si quelque chose semble suspect, c\'est probablement une arnaque !',
            Colors.red,
            Icons.warning,
          ),
          const SizedBox(height: 20),
          // Wallets
          _buildSecuritySection(
            context,
            '💼 Sécurité des Wallets',
            'Un wallet (portefeuille) est l\'endroit où vous stockez vos cryptomonnaies. Il existe différents types avec différents niveaux de sécurité.',
            [
              'Hot Wallet (en ligne) : Pratique mais moins sécurisé',
              'Cold Wallet (hors ligne) : Plus sécurisé, idéal pour de gros montants',
              'Ne partagez JAMAIS votre phrase de récupération (seed phrase)',
              'Stockez votre phrase de récupération dans un endroit sûr et secret',
              'Utilisez des wallets officiels et vérifiés',
              'Activez l\'authentification à deux facteurs (2FA)',
              'Vérifiez régulièrement vos transactions',
            ],
            '💡 Pour de gros montants, utilisez un hardware wallet (Ledger, Trezor)',
            Colors.blue,
            Icons.account_balance_wallet,
          ),
          const SizedBox(height: 20),
          // 2FA
          _buildSecuritySection(
            context,
            '🔐 Authentification à Deux Facteurs (2FA)',
            'La 2FA ajoute une couche de sécurité supplémentaire à vos comptes en ligne.',
            [
              'Activez la 2FA sur tous vos comptes crypto',
              'Utilisez une application d\'authentification (Google Authenticator, Authy)',
              'Évitez la 2FA par SMS si possible (moins sécurisé)',
              'Gardez vos codes de récupération en sécurité',
              'Ne partagez jamais vos codes 2FA',
              'Vérifiez que la 2FA est activée après chaque connexion',
            ],
            '💡 La 2FA est comme une deuxième serrure sur votre porte : elle rend le vol beaucoup plus difficile !',
            Colors.green,
            Icons.lock,
          ),
          const SizedBox(height: 20),
          // Bonnes pratiques générales
          _buildSecuritySection(
            context,
            '✅ Bonnes Pratiques Générales',
            'Adoptez ces habitudes pour protéger vos cryptomonnaies au quotidien.',
            [
              'Utilisez des mots de passe forts et uniques',
              'Activez les notifications pour vos transactions',
              'Vérifiez l\'adresse de réception avant chaque envoi',
              'Ne stockez pas toutes vos cryptos au même endroit',
              'Faites des sauvegardes régulières de vos wallets',
              'Mettez à jour régulièrement vos applications',
              'Éduquez-vous continuellement sur les nouvelles arnaques',
            ],
            '💡 La meilleure sécurité est la prévention. Restez informé !',
            Colors.teal,
            Icons.check_circle,
          ),
          const SizedBox(height: 20),
          // Signes d'alerte
          _buildSecuritySection(
            context,
            '🚨 Signes d\'Alerte',
            'Reconnaissez ces signes pour éviter les arnaques.',
            [
              'Demande de clés privées ou phrase de récupération',
              'Offres de "doublement" de vos cryptos',
              'Pression pour agir rapidement',
              'Promesses de gains garantis',
              'Demande de paiement en cryptos pour "débloquer" un prix',
              'Sites web avec des fautes d\'orthographe',
              'URLs qui ressemblent mais ne sont pas les vraies',
            ],
            '⚠️ En cas de doute, arrêtez tout et vérifiez auprès de sources officielles !',
            Colors.orange,
            Icons.error,
          ),
          const SizedBox(height: 20),
          // Ressources
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.blue.withOpacity(0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.library_books, color: Colors.blue[700]),
                    const SizedBox(width: 8),
                    Text(
                      'Ressources Utiles',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[700],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildResourceItem(
                  'Site officiel CoinGecko',
                  'Pour vérifier les prix et informations',
                  Icons.verified,
                ),
                const SizedBox(height: 12),
                _buildResourceItem(
                  'Communautés crypto',
                  'Reddit, Discord pour poser des questions',
                  Icons.people,
                ),
                const SizedBox(height: 12),
                _buildResourceItem(
                  'Applications 2FA recommandées',
                  'Google Authenticator, Authy, Microsoft Authenticator',
                  Icons.security,
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSecuritySection(
    BuildContext context,
    String title,
    String description,
    List<String> tips,
    String note,
    Color color,
    IconData icon,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white70 : Colors.grey[800],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Conseils pratiques :',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 12),
            ...tips.map((tip) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 20,
                      color: color,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tip,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white70 : Colors.grey[800],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: color.withOpacity(0.3),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    size: 20,
                    color: color,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      note,
                      style: TextStyle(
                        fontSize: 13,
                        color: color,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResourceItem(String title, String description, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.blue[700]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[700],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.blue[900],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAdvancedCoursesPromo(bool isDark, Function(bool)? toggleTheme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple[700]!, Colors.purple[400]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.school, size: 40, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cours Avancés',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Accédez à des cours approfondis sur le trading, la DeFi, les NFT et plus encore',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.lock, size: 18, color: Colors.white.withOpacity(0.9)),
              const SizedBox(width: 6),
              Text(
                'Connexion requise',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.9),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () async {
              final isLoggedIn = await AuthService.isLoggedIn();
              if (!mounted) return;
              if (isLoggedIn) {
                if (toggleTheme != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdvancedCoursesScreen(
                        toggleTheme: toggleTheme,
                      ),
                    ),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Connectez-vous pour accéder aux cours avancés'),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
            },
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Accéder aux cours'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.purple[700],
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
