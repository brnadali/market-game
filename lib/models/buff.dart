import 'package:flutter/material.dart';

/// Token ile alınan, bir tura özel güçlendiriciler.
enum BuffType {
  // +10 saniye ek süre
  extraTime,
  // İlk yasaklı dokunuşu engeller
  shield,
  // Müşteri sabrı %50 daha uzun
  calmCustomer,
  // Raf %25 daha yavaş yenilenir
  slowShelf,
}

extension BuffInfo on BuffType {
  /// Token fiyatı.
  int get price {
    switch (this) {
      case BuffType.extraTime:
        return 20;
      case BuffType.shield:
        return 25;
      case BuffType.calmCustomer:
        return 20;
      case BuffType.slowShelf:
        return 30;
    }
  }

  IconData get icon {
    switch (this) {
      case BuffType.extraTime:
        return Icons.more_time_rounded;
      case BuffType.shield:
        return Icons.shield_rounded;
      case BuffType.calmCustomer:
        return Icons.self_improvement_rounded;
      case BuffType.slowShelf:
        return Icons.slow_motion_video_rounded;
    }
  }

  Color get color {
    switch (this) {
      case BuffType.extraTime:
        return const Color(0xFF3D8BD9);
      case BuffType.shield:
        return const Color(0xFF7E57C2);
      case BuffType.calmCustomer:
        return const Color(0xFF43A047);
      case BuffType.slowShelf:
        return const Color(0xFFFB8C00);
    }
  }

  static const int extraTimeSeconds = 10;
  static const double calmMultiplier = 1.5;
  static const double slowShelfMultiplier = 1.25;
}
