import '../../../models/level_data.dart';

class LevelRepository {
  LevelRepository._();

  // ============================================================
  // LEVEL COUNT
  // ============================================================

  static const int levelCount = 20;

  // ============================================================
  // LEVELS
  // ============================================================

  static final List<LevelData> levels = [
    // ============================================================
    // LEVEL 1
    // ============================================================
    const LevelData(
      level: 1,
      targetScore: 10,
      duration: 60,
      orderSize: 3,
      productSpeed: 1200,
      availableProductCount: 5,
    ),

    // ============================================================
    // LEVEL 2
    // ============================================================
    const LevelData(
      level: 2,
      targetScore: 20,
      duration: 60,
      orderSize: 3,
      productSpeed: 1100,
      availableProductCount: 7,
    ),

    // ============================================================
    // LEVEL 3
    // COMBO BAŞLIYOR
    // ============================================================
    const LevelData(
      level: 3,
      targetScore: 30,
      duration: 60,
      orderSize: 4,
      productSpeed: 1000,
      availableProductCount: 9,
    ),

    // ============================================================
    // LEVEL 4
    // ============================================================
    const LevelData(
      level: 4,
      targetScore: 45,
      duration: 60,
      orderSize: 4,
      productSpeed: 950,
      availableProductCount: 11,
    ),

    // ============================================================
    // LEVEL 5
    // ============================================================
    const LevelData(
      level: 5,
      targetScore: 60,
      duration: 65,
      orderSize: 5,
      productSpeed: 900,
      availableProductCount: 13,
    ),

    // ============================================================
    // LEVEL 6
    // ============================================================
    const LevelData(
      level: 6,
      targetScore: 80,
      duration: 65,
      orderSize: 5,
      productSpeed: 850,
      availableProductCount: 15,
    ),

    // ============================================================
    // LEVEL 7
    // ============================================================
    const LevelData(
      level: 7,
      targetScore: 105,
      duration: 70,
      orderSize: 6,
      productSpeed: 800,
      availableProductCount: 18,
    ),

    // ============================================================
    // LEVEL 8
    // ============================================================
    const LevelData(
      level: 8,
      targetScore: 135,
      duration: 70,
      orderSize: 6,
      productSpeed: 750,
      availableProductCount: 20,
    ),

    // ============================================================
    // LEVEL 9
    // ============================================================
    const LevelData(
      level: 9,
      targetScore: 170,
      duration: 75,
      orderSize: 7,
      productSpeed: 700,
      availableProductCount: 23,
    ),

    // ============================================================
    // LEVEL 10
    // ============================================================
    const LevelData(
      level: 10,
      targetScore: 220,
      duration: 80,
      orderSize: 7,
      productSpeed: 650,
      availableProductCount: 30,
    ),

    // ============================================================
    // LEVEL 11
    // SABIR BARI BAŞLIYOR
    // ============================================================
    const LevelData(
      level: 11,
      targetScore: 240,
      duration: 80,
      orderSize: 7,
      productSpeed: 640,
      availableProductCount: 30,
      patiencePerItem: 2.4,
    ),

    // ============================================================
    // LEVEL 12
    // ============================================================
    const LevelData(
      level: 12,
      targetScore: 260,
      duration: 80,
      orderSize: 7,
      productSpeed: 620,
      availableProductCount: 30,
      patiencePerItem: 2.3,
    ),

    // ============================================================
    // LEVEL 13
    // ============================================================
    const LevelData(
      level: 13,
      targetScore: 300,
      duration: 85,
      orderSize: 7,
      productSpeed: 600,
      availableProductCount: 30,
      patiencePerItem: 2.2,
    ),

    // ============================================================
    // LEVEL 14
    // ============================================================
    const LevelData(
      level: 14,
      targetScore: 330,
      duration: 85,
      orderSize: 8,
      productSpeed: 590,
      availableProductCount: 30,
      patiencePerItem: 2.1,
    ),

    // ============================================================
    // LEVEL 15
    // ============================================================
    const LevelData(
      level: 15,
      targetScore: 360,
      duration: 90,
      orderSize: 8,
      productSpeed: 580,
      availableProductCount: 30,
      patiencePerItem: 2.0,
    ),

    // ============================================================
    // LEVEL 16
    // ============================================================
    const LevelData(
      level: 16,
      targetScore: 410,
      duration: 90,
      orderSize: 8,
      productSpeed: 570,
      availableProductCount: 30,
      patiencePerItem: 1.95,
    ),

    // ============================================================
    // LEVEL 17
    // ============================================================
    const LevelData(
      level: 17,
      targetScore: 445,
      duration: 95,
      orderSize: 8,
      productSpeed: 560,
      availableProductCount: 30,
      patiencePerItem: 1.9,
    ),

    // ============================================================
    // LEVEL 18
    // ============================================================
    const LevelData(
      level: 18,
      targetScore: 480,
      duration: 95,
      orderSize: 9,
      productSpeed: 550,
      availableProductCount: 30,
      patiencePerItem: 1.85,
    ),

    // ============================================================
    // LEVEL 19
    // ============================================================
    const LevelData(
      level: 19,
      targetScore: 520,
      duration: 100,
      orderSize: 9,
      productSpeed: 540,
      availableProductCount: 30,
      patiencePerItem: 1.8,
    ),

    // ============================================================
    // LEVEL 20
    // FINAL LEVEL
    // ============================================================
    const LevelData(
      level: 20,
      targetScore: 560,
      duration: 100,
      orderSize: 9,
      productSpeed: 520,
      availableProductCount: 30,
      patiencePerItem: 1.7,
    ),
  ];
}
