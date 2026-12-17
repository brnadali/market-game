import 'package:flutter/material.dart';

/// Raf görünümü (Para ile alınır).
class ShelfSkin {
  final String id;
  final int price;
  final Color wood;
  final Color woodDark;
  final Color slot;
  final Color slotShadow;

  /// Doluysa satılmaz; bu yıldız sandığından çıkar.
  final int? chestStars;

  const ShelfSkin({
    required this.id,
    required this.price,
    required this.wood,
    required this.woodDark,
    required this.slot,
    required this.slotShadow,
    this.chestStars,
  });

  bool get chestOnly => chestStars != null;
}

/// Zemin karosu görünümü (Para ile alınır).
class FloorSkin {
  final String id;
  final int price;
  final Color base;
  final Color tile;

  /// Doluysa satılmaz; bu yıldız sandığından çıkar.
  final int? chestStars;

  const FloorSkin({
    required this.id,
    required this.price,
    required this.base,
    required this.tile,
    this.chestStars,
  });

  bool get chestOnly => chestStars != null;
}
