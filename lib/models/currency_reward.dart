class CurrencyReward {
  CurrencyReward._();

  // ------------------------------------------------------------
  // LEVEL MODE
  // ------------------------------------------------------------

  /// Level tamamlandığında verilen Money.
  static int levelMoney(int level) {
    return 20 + (level * 5);
  }

  /// Level tamamlandığında verilen Token.
  static int levelTokens(int level) {
    return 5 + level;
  }

  /// Yıldız başına para çarpanı: 1 yıldız %100, 2 yıldız %120, 3 yıldız %140.
  static double starMultiplier(int stars) => 1 + 0.2 * (stars - 1).clamp(0, 2);

  /// Tekrar oynanan levelde verilen taban ödül oranı.
  static const double replayRate = 0.25;

  /// Tekrar oynamada her yeni kazanılan yıldız için bonus.
  static const int newStarMoney = 15;
  static const int newStarTokens = 3;

  /// Level ödülü. İlk tamamlamada tam ödül (yıldızla artar);
  /// tekrarlarda taban ödülün %25'i ve yeni yıldız başına bonus.
  static ({int money, int tokens}) levelReward({
    required int level,
    required int stars,
    required int previousStars,
    required bool firstClear,
  }) {
    if (firstClear) {
      return (
        money: (levelMoney(level) * starMultiplier(stars)).round(),
        tokens: levelTokens(level),
      );
    }
    final newStars = (stars - previousStars).clamp(0, 3);
    return (
      money: (levelMoney(level) * replayRate).round() + newStars * newStarMoney,
      tokens: newStars * newStarTokens,
    );
  }

  // ------------------------------------------------------------
  // FREE MODE
  // ------------------------------------------------------------

  /// Free Mode'da tamamlanan her siparişte verilen Money.
  static const int freeOrderMoney = 2;

  /// Free Mode'da tamamlanan her siparişte verilen Token.
  static const int freeOrderTokens = 1;

  // ------------------------------------------------------------
  // CHALLENGE MODE
  // ------------------------------------------------------------

  /// Challenge Mode'da tamamlanan her siparişte verilen Money.
  static const int challengeOrderMoney = 5;

  /// Challenge Mode'da tamamlanan her siparişte verilen Token.
  static const int challengeOrderTokens = 2;
}
