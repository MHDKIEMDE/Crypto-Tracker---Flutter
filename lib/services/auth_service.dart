import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _keyIsLoggedIn = 'isLoggedIn';
  static const String _keyUserPhone = 'userPhone';
  static const String _keyUserName = 'userName';

  // Vérifier si l'utilisateur est connecté
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  // Obtenir le numéro de téléphone de l'utilisateur connecté
  static Future<String?> getUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserPhone);
  }

  // Obtenir le nom de l'utilisateur
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName);
  }

  // Connexion
  static Future<bool> login(String phone, String password) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Normaliser le numéro de téléphone (enlever espaces, tirets, etc.)
    final cleanPhone = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    
    // Vérifier si l'utilisateur existe
    final savedPhone = prefs.getString('user_$cleanPhone');
    final savedPassword = prefs.getString('password_$cleanPhone');
    
    if (savedPhone == cleanPhone && savedPassword == password) {
      await prefs.setBool(_keyIsLoggedIn, true);
      await prefs.setString(_keyUserPhone, cleanPhone);
      final userName = prefs.getString('name_$cleanPhone') ?? 'Utilisateur';
      await prefs.setString(_keyUserName, userName);
      return true;
    }
    
    return false;
  }

  // Inscription
  static Future<bool> signup(String name, String phone, String password) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Normaliser le numéro de téléphone
    final cleanPhone = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    
    // Vérifier si le numéro de téléphone existe déjà
    final existingPhone = prefs.getString('user_$cleanPhone');
    if (existingPhone != null) {
      return false; // Numéro de téléphone déjà utilisé
    }
    
    // Sauvegarder les informations
    await prefs.setString('user_$cleanPhone', cleanPhone);
    await prefs.setString('password_$cleanPhone', password);
    await prefs.setString('name_$cleanPhone', name);
    
    // Connecter automatiquement
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyUserPhone, cleanPhone);
    await prefs.setString(_keyUserName, name);
    
    return true;
  }

  // Déconnexion
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, false);
    await prefs.remove(_keyUserPhone);
    await prefs.remove(_keyUserName);
  }
}

