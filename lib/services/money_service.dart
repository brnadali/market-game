import 'package:shared_preferences/shared_preferences.dart';

class MoneyService {
  MoneyService._();

  static const String _moneyKey = 'player_money';

  static Future<int> getMoney() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    return prefs.getInt(_moneyKey) ?? 0;
  }

  static Future<int> addMoney(int amount) async {
    if (amount <= 0) {
      return getMoney();
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final int currentMoney = prefs.getInt(_moneyKey) ?? 0;

    final int newMoney = currentMoney + amount;

    await prefs.setInt(_moneyKey, newMoney);

    return newMoney;
  }

  static Future<bool> spendMoney(int amount) async {
    if (amount <= 0) {
      return true;
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final int currentMoney = prefs.getInt(_moneyKey) ?? 0;

    if (currentMoney < amount) {
      return false;
    }

    final int newMoney = currentMoney - amount;

    await prefs.setInt(_moneyKey, newMoney);

    return true;
  }

  static Future<void> saveMoney(int money) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_moneyKey, money);
  }

  static Future<void> resetMoney() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_moneyKey, 0);
  }
}
