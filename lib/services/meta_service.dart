import 'package:shared_preferences/shared_preferences.dart';

import '../models/progression.dart';

/// Günlük görevler, giriş serisi, başarımlar, sandıklar ve kalıcı
/// istatistiklerin kaydı.
class MetaService {
  MetaService._();

  static String _statKey(StatKey k) => 'stat_${k.name}';

  // Sadece bu istatistikler ayrıca saklanır; diğerleri hesaplanır.
  static const storedStats = {
    StatKey.orders,
    StatKey.maxCombo,
    StatKey.vipServed,
    StatKey.boostsUsed,
    StatKey.questsDone,
  };

  static const _achClaimed = 'ach_claimed';
  static const _chestsClaimed = 'chests_claimed';
  static const _dailyDay = 'daily_day';
  static const _dailyIds = 'daily_ids';
  static const _dailyProgress = 'daily_progress';
  static const _dailyClaimed = 'daily_claimed';
  static const _loginLast = 'login_last';
  static const _loginStreak = 'login_streak';

  // ---------------- İSTATİSTİK ----------------

  static Future<Map<StatKey, int>> getStats() async {
    final prefs = await SharedPreferences.getInstance();
    return {for (final k in storedStats) k: prefs.getInt(_statKey(k)) ?? 0};
  }

  static Future<void> saveStat(StatKey k, int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_statKey(k), value);
  }

  // ---------------- BAŞARIM / SANDIK ----------------

  static Future<Set<String>> getClaimedAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    return {...?prefs.getStringList(_achClaimed)};
  }

  static Future<void> saveClaimedAchievements(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_achClaimed, ids.toList());
  }

  static Future<Set<int>> getClaimedChests() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      for (final s in prefs.getStringList(_chestsClaimed) ?? const <String>[])
        ?int.tryParse(s),
    };
  }

  static Future<void> saveClaimedChests(Set<int> stars) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_chestsClaimed, [for (final s in stars) '$s']);
  }

  // ---------------- GÜNLÜK GÖREV ----------------

  static Future<DailyState> getDaily() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_dailyIds) ?? const <String>[];
    final progress = prefs.getStringList(_dailyProgress) ?? const <String>[];
    return DailyState(
      day: prefs.getString(_dailyDay),
      ids: ids,
      progress: [
        for (var i = 0; i < ids.length; i++)
          i < progress.length ? int.tryParse(progress[i]) ?? 0 : 0,
      ],
      claimed: {...?prefs.getStringList(_dailyClaimed)},
    );
  }

  static Future<void> saveDaily(DailyState d) async {
    final prefs = await SharedPreferences.getInstance();
    if (d.day != null) await prefs.setString(_dailyDay, d.day!);
    await prefs.setStringList(_dailyIds, d.ids);
    await prefs.setStringList(_dailyProgress, [
      for (final p in d.progress) '$p',
    ]);
    await prefs.setStringList(_dailyClaimed, d.claimed.toList());
  }

  // ---------------- GİRİŞ SERİSİ ----------------

  static Future<(String?, int)> getLogin() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString(_loginLast), prefs.getInt(_loginStreak) ?? 0);
  }

  static Future<void> saveLogin(String day, int streak) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_loginLast, day);
    await prefs.setInt(_loginStreak, streak);
  }

  // ---------------- SIFIRLA ----------------

  static Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    for (final k in storedStats) {
      await prefs.remove(_statKey(k));
    }
    for (final key in [
      _achClaimed,
      _chestsClaimed,
      _dailyDay,
      _dailyIds,
      _dailyProgress,
      _dailyClaimed,
      _loginLast,
      _loginStreak,
    ]) {
      await prefs.remove(key);
    }
  }
}

/// O günün görevleri ve ilerlemesi.
class DailyState {
  String? day;
  List<String> ids;
  List<int> progress;
  Set<String> claimed;

  DailyState({
    required this.day,
    required this.ids,
    required this.progress,
    required this.claimed,
  });
}
