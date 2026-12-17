import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_mode.dart';

class HighScoreService {
  HighScoreService._();

  // Eski sürümdeki tek ortak rekor anahtarı (geçiş için okunur).
  static const String _legacyHighScoreKey = 'market_game_high_score';

  static const String _freeModeCompletedOrdersKey =
      'free_mode_completed_orders';

  static String _key(GameMode mode) => 'high_score_${mode.name}';

  // ============================================================
  // HIGH SCORE (mod başına)
  // ============================================================

  static Future<int> getHighScore(GameMode mode) async {
    final prefs = await SharedPreferences.getInstance();

    final value = prefs.getInt(_key(mode));
    if (value != null) return value;

    // v1.0'dan geçiş: eski ortak rekor her modun başlangıç rekoru olur.
    return prefs.getInt(_legacyHighScoreKey) ?? 0;
  }

  static Future<Map<GameMode, int>> getAllHighScores() async {
    return {for (final mode in GameMode.values) mode: await getHighScore(mode)};
  }

  /// Sadece daha yüksek skor kaydedilir.
  static Future<void> saveHighScore(GameMode mode, int score) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getHighScore(mode);

    if (score > current) {
      await prefs.setInt(_key(mode), score);
    } else if (prefs.getInt(_key(mode)) == null) {
      await prefs.setInt(_key(mode), current);
    }
  }

  static Future<void> resetHighScores() async {
    final prefs = await SharedPreferences.getInstance();
    for (final mode in GameMode.values) {
      await prefs.setInt(_key(mode), 0);
    }
    await prefs.remove(_legacyHighScoreKey);
  }

  // ============================================================
  // FREE MODE
  // ============================================================

  static Future<int> getFreeModeCompletedOrders() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_freeModeCompletedOrdersKey) ?? 0;
  }

  static Future<void> saveFreeModeCompletedOrders(int completedOrders) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_freeModeCompletedOrdersKey) ?? 0;

    // Sipariş ilerlemesi geri gitmesin.
    if (completedOrders <= current) return;

    await prefs.setInt(_freeModeCompletedOrdersKey, completedOrders);
  }

  static Future<void> resetFreeModeProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_freeModeCompletedOrdersKey, 0);
  }
}
