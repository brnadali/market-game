class LevelData {
  final int level;

  // Ulaşılması gereken puan
  final int targetScore;

  // Level süresi
  final int duration;

  // Müşterinin isteyeceği ürün sayısı
  final int orderSize;

  // Ürünlerin değişme süresi (ms)
  final int productSpeed;

  // Levelde kullanılabilecek ürün sayısı
  final int availableProductCount;

  // Sabır sistemi: sipariş başına ürün başı saniye.
  // null ise bu levelde sabır barı yoktur.
  final double? patiencePerItem;

  const LevelData({
    required this.level,
    required this.targetScore,
    required this.duration,
    required this.orderSize,
    required this.productSpeed,
    required this.availableProductCount,
    this.patiencePerItem,
  });

  bool get hasPatience => patiencePerItem != null;

  /// VIP müşteri olasılığı (Level 13+). VIP siparişleri çift puan verir
  /// ama VIP daha sabırsızdır.
  double get vipChance {
    if (level >= 16) return 0.25;
    if (level >= 13) return 0.2;
    return 0;
  }

  bool get hasVip => vipChance > 0;

  /// Yoğun saat (Level 16+): tur içinde iki kez 8 saniyelik hızlı raf,
  /// çift puan.
  bool get hasRushHour => level >= 16;
}
