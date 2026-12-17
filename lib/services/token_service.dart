import 'package:shared_preferences/shared_preferences.dart';

class TokenService {
  TokenService._();

  static const String _tokenKey = 'player_tokens';

  static Future<int> getTokens() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    return prefs.getInt(_tokenKey) ?? 0;
  }

  static Future<int> addTokens(int amount) async {
    if (amount <= 0) {
      return getTokens();
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final int currentTokens = prefs.getInt(_tokenKey) ?? 0;

    final int newTokens = currentTokens + amount;

    await prefs.setInt(_tokenKey, newTokens);

    return newTokens;
  }

  static Future<bool> spendTokens(int amount) async {
    if (amount <= 0) {
      return true;
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final int currentTokens = prefs.getInt(_tokenKey) ?? 0;

    if (currentTokens < amount) {
      return false;
    }

    final int newTokens = currentTokens - amount;

    await prefs.setInt(_tokenKey, newTokens);

    return true;
  }

  static Future<void> saveTokens(int tokens) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_tokenKey, tokens);
  }

  static Future<void> resetTokens() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_tokenKey, 0);
  }
}
