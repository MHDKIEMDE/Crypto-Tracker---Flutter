import 'package:flutter/material.dart';

class CryptoItem {
  final String id;
  final int rank;
  final String name;
  final String symbol;
  final double price;
  final String marketCap;
  final double change;
  final Color iconColor;
  final bool isPositive;
  final String? imageUrl;

  CryptoItem({
    required this.id,
    required this.rank,
    required this.name,
    required this.symbol,
    required this.price,
    required this.marketCap,
    required this.change,
    required this.iconColor,
    this.isPositive = false,
    this.imageUrl,
  });
}

