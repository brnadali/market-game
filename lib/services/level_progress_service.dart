import 'package:shared_preferences/shared_preferences.dart';

class LevelProgressService {
  LevelProgressService._();

  static const String _highestUnlockedLevelKey = 'highest_unlocked_level';

  // ============================================================
  // GET HIGHEST UNLOCKED LEVEL
  // ============================================================

  static Future<int> getHighestUnlockedLevel() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getInt(_highestUnlockedLevelKey) ?? 1;
  }

  // ============================================================
  // SET HIGHEST UNLOCKED LEVEL
  // ============================================================

  static Future<void> setHighestUnlockedLevel(int level) async {
    final prefs = await SharedPreferences.getInstance();

    final current = prefs.getInt(_highestUnlockedLevelKey) ?? 1;

    // İlerleme geri gitmesin.
    if (level <= current) {
      return;
    }

    await prefs.setInt(_highestUnlockedLevelKey, level);
  }

  // ============================================================
  // UNLOCK LEVEL
  // ============================================================

  static Future<void> unlockLevel(int level) async {
    await setHighestUnlockedLevel(level);
  }

  // ============================================================
  // STARS (level başına en iyi yıldız, 0-3)
  // ============================================================

  static String _starsKey(int level) => 'level_stars_$level';

  static Future<Map<int, int>> getAllStars(int levelCount) async {
    final prefs = await SharedPreferences.getInstance();
    return {
      for (var l = 1; l <= levelCount; l++) l: prefs.getInt(_starsKey(l)) ?? 0,
    };
  }

  /// Sadece daha iyi sonuç kaydedilir.
  static Future<void> saveStars(int level, int stars) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_starsKey(level)) ?? 0;
    if (stars > current) {
      await prefs.setInt(_starsKey(level), stars);
    }
  }

  // ============================================================
  // RESET PROGRESS
  // ============================================================

  static Future<void> resetProgress() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_highestUnlockedLevelKey, 1);

    for (final key in prefs.getKeys().toList()) {
      if (key.startsWith('level_stars_')) {
        await prefs.remove(key);
      }
    }
  }
}
