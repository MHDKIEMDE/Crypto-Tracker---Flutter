# Instructions de Refactorisation

## ✅ Fichiers créés

1. ✅ `models/crypto_item.dart` - Modèle CryptoItem
2. ✅ `screens/splash_screen.dart` - Écran de démarrage
3. ✅ `widgets/crypto_card.dart` - Widget de carte crypto

## 📝 Fichiers restants à créer

### 1. screens/crypto_tracker_page.dart
**Lignes à extraire:** 234-1162 de main.dart
**Contenu:**
- Classe `CryptoTrackerApp` (lignes 234-245)
- Classe `CryptoTrackerPage` (lignes 247-1162)
- Toutes les méthodes et widgets associés

**Imports nécessaires:**
```dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/crypto_item.dart';
import '../widgets/crypto_card.dart';
import 'crypto_detail_screen.dart';
import 'education_screen.dart';
```

### 2. screens/crypto_detail_screen.dart
**Lignes à extraire:** 1334-1978 de main.dart
**Contenu:**
- Classe `CryptoDetailScreen` complète

**Imports nécessaires:**
```dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';
import '../models/crypto_item.dart';
import 'exchanges_screen.dart';
import 'education_screen.dart';
```

### 3. screens/exchanges_screen.dart
**Lignes à extraire:** 1979-2401 de main.dart
**Contenu:**
- Classe `ExchangesScreen` complète

**Imports nécessaires:**
```dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
```

### 4. screens/education_screen.dart
**Lignes à extraire:** 2402-2576 de main.dart
**Contenu:**
- Classe `EducationScreen` complète

**Imports nécessaires:**
```dart
import 'package:flutter/material.dart';
```

## 🔄 Mise à jour de main.dart

Une fois tous les fichiers créés, remplacer le contenu de `main.dart` par:

```dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('darkMode') ?? false;
    });
  }

  void toggleTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', isDark);
    setState(() {
      _isDarkMode = isDark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Colors.teal,
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.light(
          primary: Colors.teal,
          secondary: Colors.teal[700]!,
        ),
      ),
      darkTheme: ThemeData(
        primaryColor: Colors.teal,
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: Colors.teal,
          secondary: Colors.teal[300]!,
          surface: Colors.grey[900]!,
          background: Colors.grey[850]!,
        ),
      ),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: SplashScreen(toggleTheme: toggleTheme),
    );
  }
}
```

## 📋 Checklist

- [x] Créer models/crypto_item.dart
- [x] Créer screens/splash_screen.dart
- [x] Créer widgets/crypto_card.dart
- [ ] Créer screens/crypto_tracker_page.dart
- [ ] Créer screens/crypto_detail_screen.dart
- [ ] Créer screens/exchanges_screen.dart
- [ ] Créer screens/education_screen.dart
- [ ] Mettre à jour main.dart
- [ ] Tester l'application
- [ ] Supprimer l'ancien main.dart (faire une sauvegarde d'abord!)

