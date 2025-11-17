import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _keyIsLoggedIn = 'isLoggedIn';
  static const String _keyUserEmail = 'userEmail';
  static const String _keyUserName = 'userName';

  // Vérifier si l'utilisateur est connecté
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  // Obtenir l'email de l'utilisateur connecté
  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserEmail);
  }

  // Obtenir le nom de l'utilisateur
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName);
  }

  // Connexion
  static Future<bool> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Vérifier si l'utilisateur existe
    final savedEmail = prefs.getString('user_$email');
    final savedPassword = prefs.getString('password_$email');
    
    if (savedEmail == email && savedPassword == password) {
      await prefs.setBool(_keyIsLoggedIn, true);
      await prefs.setString(_keyUserEmail, email);
      final userName = prefs.getString('name_$email') ?? 'Utilisateur';
      await prefs.setString(_keyUserName, userName);
      return true;
    }
    
    return false;
  }

  // Inscription
  static Future<bool> signup(String name, String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Vérifier si l'email existe déjà
    final existingEmail = prefs.getString('user_$email');
    if (existingEmail != null) {
      return false; // Email déjà utilisé
    }
    
    // Sauvegarder les informations
    await prefs.setString('user_$email', email);
    await prefs.setString('password_$email', password);
    await prefs.setString('name_$email', name);
    
    // Connecter automatiquement
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyUserEmail, email);
    await prefs.setString(_keyUserName, name);
    
    return true;
  }

  // Déconnexion
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, false);
    await prefs.remove(_keyUserEmail);
    await prefs.remove(_keyUserName);
  }
}

