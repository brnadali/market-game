import 'package:flutter/material.dart';

import 'buff.dart';

// ================================================================
// MARKET BÖLÜMLERİ
// ================================================================

/// 20 level dört markete ayrılır; her birinin kendi tente rengi var.
class Chapter {
  final String id;
  final int firstLevel;
  final int lastLevel;
  final Color awning;
  final Color awningDark;
  final IconData icon;

  const Chapter({
    required this.id,
    required this.firstLevel,
    required this.lastLevel,
    required this.awning,
    required this.awningDark,
    required this.icon,
  });

  int get levelCount => lastLevel - firstLevel + 1;

  bool contains(int level) => level >= firstLevel && level <= lastLevel;
}

class Chapters {
  Chapters._();

  static const List<Chapter> all = [
    Chapter(
      id: 'corner',
      firstLevel: 1,
      lastLevel: 5,
      awning: Color(0xFFE4572E),
      awningDark: Color(0xFFB23C1A),
      icon: Icons.storefront_rounded,
    ),
    Chapter(
      id: 'grocer',
      firstLevel: 6,
      lastLevel: 10,
      awning: Color(0xFF4CAF50),
      awningDark: Color(0xFF2E7D32),
      icon: Icons.eco_rounded,
    ),
    Chapter(
      id: 'super',
      firstLevel: 11,
      lastLevel: 15,
      awning: Color(0xFF3D8BD9),
      awningDark: Color(0xFF24609E),
      icon: Icons.shopping_cart_rounded,
    ),
    Chapter(
      id: 'hyper',
      firstLevel: 16,
      lastLevel: 20,
      awning: Color(0xFF8E5BC8),
      awningDark: Color(0xFF5E3A8C),
      icon: Icons.local_mall_rounded,
    ),
  ];

  static Chapter forLevel(int level) =>
      all.firstWhere((c) => c.contains(level), orElse: () => all.last);

  /// Bu level yeni bir bölümün ilk leveli mi?
  static Chapter? startingAt(int level) {
    for (final c in all) {
      if (c.firstLevel == level) return c;
    }
    return null;
  }
}

// ================================================================
// KADEMELİ AÇILANLAR
// ================================================================

/// Level ilerledikçe açılan modlar, güçlendiriciler ve mekanikler.
/// [level]: bu levele ulaşınca (kilidi açılınca) açılır.
enum Unlockable {
  freeMode(3, Icons.all_inclusive_rounded),
  shield(4, Icons.shield_rounded),
  challengeMode(6, Icons.local_fire_department_rounded),
  slowShelf(8, Icons.slow_motion_video_rounded),
  patience(11, Icons.hourglass_bottom_rounded),
  calmCustomer(11, Icons.self_improvement_rounded),
  vip(13, Icons.workspace_premium_rounded),
  rushHour(16, Icons.bolt_rounded);

  final int level;
  final IconData icon;

  const Unlockable(this.level, this.icon);

  bool isUnlocked(int highestUnlockedLevel) => highestUnlockedLevel >= level;

  /// Bu levele yeni ulaşınca açılanlar.
  static List<Unlockable> unlockedAt(int level) =>
      values.where((u) => u.level == level).toList();

  static Unlockable? forBuff(BuffType b) {
    switch (b) {
      case BuffType.extraTime:
        return null;
      case BuffType.shield:
        return shield;
      case BuffType.calmCustomer:
        return calmCustomer;
      case BuffType.slowShelf:
        return slowShelf;
    }
  }
}

// ================================================================
// YILDIZ SANDIKLARI
// ================================================================

class StarChest {
  final int stars;
  final int money;
  final int tokens;

  // Sadece sandıktan çıkan kozmetikler.
  final String? shelfId;
  final String? floorId;

  const StarChest({
    required this.stars,
    required this.money,
    required this.tokens,
    this.shelfId,
    this.floorId,
  });
}

class StarChests {
  StarChests._();

  static const List<StarChest> all = [
    StarChest(stars: 8, money: 80, tokens: 15),
    StarChest(stars: 18, money: 120, tokens: 25, floorId: 'market'),
    StarChest(stars: 30, money: 180, tokens: 35, shelfId: 'gold'),
    StarChest(stars: 45, money: 250, tokens: 45, floorId: 'marble'),
    StarChest(stars: 60, money: 400, tokens: 60, shelfId: 'royal'),
  ];
}

// ================================================================
// GÜNLÜK GÖREVLER
// ================================================================

enum QuestType {
  completeOrders,
  reachCombo,
  threeStarLevel,
  winLevels,
  playRounds,
  scoreInRound,
  useBoosts,
  serveVip,
}

class QuestDef {
  final String id;
  final QuestType type;
  final int target;
  final int money;
  final int tokens;

  // Görevin çıkabilmesi için gereken level (combo L3, VIP L13...).
  final int minLevel;

  const QuestDef({
    required this.id,
    required this.type,
    required this.target,
    required this.money,
    required this.tokens,
    this.minLevel = 1,
  });

  IconData get icon {
    switch (type) {
      case QuestType.completeOrders:
        return Icons.shopping_basket_rounded;
      case QuestType.reachCombo:
        return Icons.local_fire_department_rounded;
      case QuestType.threeStarLevel:
        return Icons.star_rounded;
      case QuestType.winLevels:
        return Icons.flag_rounded;
      case QuestType.playRounds:
        return Icons.replay_rounded;
      case QuestType.scoreInRound:
        return Icons.scoreboard_rounded;
      case QuestType.useBoosts:
        return Icons.bolt_rounded;
      case QuestType.serveVip:
        return Icons.workspace_premium_rounded;
    }
  }
}

class Quests {
  Quests._();

  static const int perDay = 3;

  static const List<QuestDef> pool = [
    QuestDef(
      id: 'orders_8',
      type: QuestType.completeOrders,
      target: 8,
      money: 30,
      tokens: 5,
    ),
    QuestDef(
      id: 'orders_20',
      type: QuestType.completeOrders,
      target: 20,
      money: 60,
      tokens: 10,
    ),
    QuestDef(
      id: 'rounds_3',
      type: QuestType.playRounds,
      target: 3,
      money: 30,
      tokens: 5,
    ),
    QuestDef(
      id: 'win_2',
      type: QuestType.winLevels,
      target: 2,
      money: 50,
      tokens: 8,
    ),
    QuestDef(
      id: 'score_60',
      type: QuestType.scoreInRound,
      target: 60,
      money: 40,
      tokens: 6,
    ),
    QuestDef(
      id: 'score_150',
      type: QuestType.scoreInRound,
      target: 150,
      money: 70,
      tokens: 12,
      minLevel: 8,
    ),
    QuestDef(
      id: 'combo_6',
      type: QuestType.reachCombo,
      target: 6,
      money: 40,
      tokens: 8,
      minLevel: 3,
    ),
    QuestDef(
      id: 'combo_12',
      type: QuestType.reachCombo,
      target: 12,
      money: 70,
      tokens: 12,
      minLevel: 6,
    ),
    QuestDef(
      id: 'three_star',
      type: QuestType.threeStarLevel,
      target: 1,
      money: 60,
      tokens: 10,
    ),
    QuestDef(
      id: 'boost_1',
      type: QuestType.useBoosts,
      target: 1,
      money: 20,
      tokens: 10,
    ),
    QuestDef(
      id: 'vip_3',
      type: QuestType.serveVip,
      target: 3,
      money: 70,
      tokens: 12,
      minLevel: 13,
    ),
  ];

  static QuestDef? byId(String id) {
    for (final q in pool) {
      if (q.id == id) return q;
    }
    return null;
  }

  /// O günün görevleri: tarihe göre sabit, farklı türlerden üç görev.
  static List<QuestDef> pickFor(String day, int highestUnlockedLevel) {
    final candidates = pool
        .where((q) => q.minLevel <= highestUnlockedLevel)
        .toList();

    // Basit, platformdan bağımsız tohum (gün değişmedikçe aynı sonuç).
    var seed = 0;
    for (final c in day.codeUnits) {
      seed = (seed * 31 + c) & 0x7fffffff;
    }

    final picked = <QuestDef>[];
    final usedTypes = <QuestType>{};
    var i = 0;
    while (picked.length < perDay && candidates.isNotEmpty && i < 200) {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      final q = candidates[seed % candidates.length];
      if (!usedTypes.contains(q.type)) {
        picked.add(q);
        usedTypes.add(q.type);
      }
      i++;
    }
    return picked;
  }
}

// ================================================================
// GÜNLÜK GİRİŞ ÖDÜLÜ
// ================================================================

class LoginRewards {
  LoginRewards._();

  /// 7 günlük seri: (para, token).
  static const List<(int, int)> days = [
    (20, 0),
    (0, 8),
    (40, 0),
    (0, 12),
    (60, 0),
    (0, 18),
    (120, 30),
  ];

  /// Bugün alınacak günün sırası (1-7).
  ///
  /// [lastClaim]: son alınan gün (yyyy-mm-dd), [streak]: o gün itibarıyla
  /// serideki gün sayısı. Dün alınmışsa seri devam eder, yoksa baştan.
  static int nextDay({
    required String? lastClaim,
    required int streak,
    required String today,
    required String yesterday,
  }) {
    if (lastClaim == yesterday) return (streak % days.length) + 1;
    if (lastClaim == today) return streak.clamp(1, days.length);
    return 1;
  }
}

// ================================================================
// BAŞARIMLAR
// ================================================================

enum StatKey {
  orders,
  maxCombo,
  levelsCleared,
  stars,
  freeBest,
  challengeBest,
  vipServed,
  boostsUsed,
  cosmeticsOwned,
  questsDone,
}

class AchievementDef {
  final String id;
  final StatKey stat;
  final int target;
  final int money;
  final int tokens;
  final IconData icon;

  const AchievementDef({
    required this.id,
    required this.stat,
    required this.target,
    required this.money,
    required this.tokens,
    required this.icon,
  });
}

class Achievements {
  Achievements._();

  static const List<AchievementDef> all = [
    AchievementDef(
      id: 'orders_10',
      stat: StatKey.orders,
      target: 10,
      money: 30,
      tokens: 5,
      icon: Icons.shopping_basket_rounded,
    ),
    AchievementDef(
      id: 'orders_100',
      stat: StatKey.orders,
      target: 100,
      money: 100,
      tokens: 15,
      icon: Icons.shopping_basket_rounded,
    ),
    AchievementDef(
      id: 'orders_500',
      stat: StatKey.orders,
      target: 500,
      money: 300,
      tokens: 40,
      icon: Icons.shopping_basket_rounded,
    ),
    AchievementDef(
      id: 'combo_10',
      stat: StatKey.maxCombo,
      target: 10,
      money: 50,
      tokens: 10,
      icon: Icons.local_fire_department_rounded,
    ),
    AchievementDef(
      id: 'combo_25',
      stat: StatKey.maxCombo,
      target: 25,
      money: 150,
      tokens: 20,
      icon: Icons.local_fire_department_rounded,
    ),
    AchievementDef(
      id: 'levels_5',
      stat: StatKey.levelsCleared,
      target: 5,
      money: 60,
      tokens: 10,
      icon: Icons.flag_rounded,
    ),
    AchievementDef(
      id: 'levels_10',
      stat: StatKey.levelsCleared,
      target: 10,
      money: 120,
      tokens: 20,
      icon: Icons.flag_rounded,
    ),
    AchievementDef(
      id: 'levels_20',
      stat: StatKey.levelsCleared,
      target: 20,
      money: 300,
      tokens: 50,
      icon: Icons.emoji_events_rounded,
    ),
    AchievementDef(
      id: 'stars_30',
      stat: StatKey.stars,
      target: 30,
      money: 100,
      tokens: 20,
      icon: Icons.star_rounded,
    ),
    AchievementDef(
      id: 'stars_60',
      stat: StatKey.stars,
      target: 60,
      money: 300,
      tokens: 40,
      icon: Icons.star_rounded,
    ),
    AchievementDef(
      id: 'free_100',
      stat: StatKey.freeBest,
      target: 100,
      money: 80,
      tokens: 10,
      icon: Icons.all_inclusive_rounded,
    ),
    AchievementDef(
      id: 'challenge_150',
      stat: StatKey.challengeBest,
      target: 150,
      money: 100,
      tokens: 15,
      icon: Icons.local_fire_department_rounded,
    ),
    AchievementDef(
      id: 'vip_10',
      stat: StatKey.vipServed,
      target: 10,
      money: 100,
      tokens: 15,
      icon: Icons.workspace_premium_rounded,
    ),
    AchievementDef(
      id: 'boosts_10',
      stat: StatKey.boostsUsed,
      target: 10,
      money: 60,
      tokens: 15,
      icon: Icons.bolt_rounded,
    ),
    AchievementDef(
      id: 'cosmetics_3',
      stat: StatKey.cosmeticsOwned,
      target: 3,
      money: 80,
      tokens: 10,
      icon: Icons.palette_rounded,
    ),
    AchievementDef(
      id: 'quests_10',
      stat: StatKey.questsDone,
      target: 10,
      money: 100,
      tokens: 20,
      icon: Icons.task_alt_rounded,
    ),
  ];
}
