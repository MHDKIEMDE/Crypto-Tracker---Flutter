import 'package:flutter/material.dart';
import '../models/crypto_item.dart';

enum CryptoCategory {
  all('Toutes', 'Toutes les cryptomonnaies'),
  bitcoin('Bitcoin', 'Bitcoin et ses forks'),
  ethereum('Ethereum', 'Ethereum et écosystème'),
  altcoins('Altcoins', 'Autres cryptomonnaies majeures'),
  memeCoins('Meme Coins', 'Meme coins populaires'),
  stablecoins('Stablecoins', 'Cryptomonnaies stables'),
  defi('DeFi', 'Tokens DeFi'),
  layer2('Layer 2', 'Solutions Layer 2'),
  shitcoins('Shitcoins', 'Petites capitalisations');

  final String label;
  final String description;

  const CryptoCategory(this.label, this.description);

  // Chemin vers l'icône PNG (fond transparent)
  String get iconPath {
    switch (this) {
      case CryptoCategory.all:
        return 'images/category_icons/all.png';
      case CryptoCategory.bitcoin:
        return 'images/category_icons/bitcoin.png';
      case CryptoCategory.ethereum:
        return 'images/category_icons/ethereum.png';
      case CryptoCategory.altcoins:
        return 'images/category_icons/altcoins.png';
      case CryptoCategory.memeCoins:
        return 'images/category_icons/meme.png';
      case CryptoCategory.stablecoins:
        return 'images/category_icons/stablecoin.png';
      case CryptoCategory.defi:
        return 'images/category_icons/defi.png';
      case CryptoCategory.layer2:
        return 'images/category_icons/layer2.png';
      case CryptoCategory.shitcoins:
        return 'images/category_icons/shitcoin.png';
    }
  }
}

class CryptoCategoryService {
  // Liste des IDs de cryptos par catégorie
  static const Set<String> bitcoinIds = {
    'bitcoin',
    'bitcoin-cash',
    'bitcoin-sv',
    'bitcoin-gold',
    'litecoin',
  };

  static const Set<String> ethereumIds = {
    'ethereum',
    'ethereum-classic',
    'wrapped-ethereum',
  };

  static const Set<String> memeCoinIds = {
    'dogecoin',
    'shiba-inu',
    'pepe',
    'floki',
    'bonk',
    'doge',
    'shib',
    'pepe-2',
    'dogelon-mars',
    'baby-doge-coin',
    'safe-moon',
    'evergrow-coin',
  };

  static const Set<String> stablecoinIds = {
    'tether',
    'usd-coin',
    'dai',
    'binance-usd',
    'true-usd',
    'frax',
    'tusd',
    'usdd',
    'paxos-standard',
    'liquity-usd',
    'usd',
    'usdc',
    'usdt',
  };

  static const Set<String> defiIds = {
    'uniswap',
    'aave',
    'chainlink',
    'maker',
    'compound',
    'curve-dao-token',
    'yearn-finance',
    'sushi',
    'pancakeswap-token',
    '1inch',
    'balancer',
    'synthetix-network-token',
  };

  static const Set<String> layer2Ids = {
    'matic-network',
    'arbitrum',
    'optimism',
    'polygon',
    'immutable-x',
    'loopring',
    'zksync',
  };

  // Détecter la catégorie d'une crypto
  static List<CryptoCategory> getCategoriesForCrypto(CryptoItem crypto) {
    final id = crypto.id.toLowerCase();
    final symbol = crypto.symbol.toLowerCase();
    final categories = <CryptoCategory>[];

    // Bitcoin
    if (bitcoinIds.contains(id) || symbol == 'btc' || symbol == 'bch' || symbol == 'bsv' || symbol == 'ltc') {
      categories.add(CryptoCategory.bitcoin);
    }

    // Ethereum
    if (ethereumIds.contains(id) || symbol == 'eth' || symbol == 'etc') {
      categories.add(CryptoCategory.ethereum);
    }

    // Meme Coins
    if (memeCoinIds.contains(id) || 
        symbol.contains('doge') || 
        symbol.contains('shib') || 
        symbol.contains('pepe') ||
        crypto.name.toLowerCase().contains('meme')) {
      categories.add(CryptoCategory.memeCoins);
    }

    // Stablecoins
    if (stablecoinIds.contains(id) || 
        symbol.contains('usd') || 
        symbol.contains('usdt') || 
        symbol.contains('usdc') ||
        crypto.name.toLowerCase().contains('stable')) {
      categories.add(CryptoCategory.stablecoins);
    }

    // DeFi
    if (defiIds.contains(id) || 
        crypto.name.toLowerCase().contains('defi') ||
        crypto.name.toLowerCase().contains('swap') ||
        crypto.name.toLowerCase().contains('finance')) {
      categories.add(CryptoCategory.defi);
    }

    // Layer 2
    if (layer2Ids.contains(id) || 
        symbol == 'matic' || 
        symbol == 'arb' || 
        symbol == 'op' ||
        crypto.name.toLowerCase().contains('layer')) {
      categories.add(CryptoCategory.layer2);
    }

    // Shitcoins (petites capitalisations ou très volatiles)
    if (crypto.rank > 50 && 
        (crypto.change.abs() > 20 || crypto.rank > 200)) {
      categories.add(CryptoCategory.shitcoins);
    }

    // Altcoins (si aucune autre catégorie et pas Bitcoin/Ethereum)
    if (categories.isEmpty && 
        !bitcoinIds.contains(id) && 
        !ethereumIds.contains(id)) {
      categories.add(CryptoCategory.altcoins);
    }

    // Toujours ajouter "all"
    if (categories.isEmpty) {
      categories.add(CryptoCategory.all);
    }

    return categories;
  }

  // Filtrer les cryptos par catégorie
  static List<CryptoItem> filterByCategory(
    List<CryptoItem> cryptos,
    CryptoCategory category,
  ) {
    if (category == CryptoCategory.all) {
      return cryptos;
    }

    return cryptos.where((crypto) {
      final categories = getCategoriesForCrypto(crypto);
      return categories.contains(category);
    }).toList();
  }

  // Obtenir toutes les catégories disponibles
  static List<CryptoCategory> getAllCategories() {
    return CryptoCategory.values;
  }
}
