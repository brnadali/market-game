import 'package:flutter/material.dart';

import '../../models/cosmetic.dart';

class CosmeticRepository {
  CosmeticRepository._();

  static const List<ShelfSkin> shelves = [
    ShelfSkin(
      id: 'oak',
      price: 0,
      wood: Color(0xFFC4824A),
      woodDark: Color(0xFF8E5528),
      slot: Color(0xFFFFF4E2),
      slotShadow: Color(0xFFE9CDA6),
    ),
    ShelfSkin(
      id: 'cherry',
      price: 150,
      wood: Color(0xFFB4553F),
      woodDark: Color(0xFF7A2E22),
      slot: Color(0xFFFFF1EA),
      slotShadow: Color(0xFFEBC5B6),
    ),
    ShelfSkin(
      id: 'mint',
      price: 250,
      wood: Color(0xFF5FAE8E),
      woodDark: Color(0xFF2F7458),
      slot: Color(0xFFF1FBF5),
      slotShadow: Color(0xFFC3E3D2),
    ),
    ShelfSkin(
      id: 'steel',
      price: 350,
      wood: Color(0xFF8A97A6),
      woodDark: Color(0xFF55606D),
      slot: Color(0xFFF4F7FA),
      slotShadow: Color(0xFFCCD5DF),
    ),
    ShelfSkin(
      id: 'night',
      price: 500,
      wood: Color(0xFF4A3F6B),
      woodDark: Color(0xFF2A2342),
      slot: Color(0xFFF3EFFF),
      slotShadow: Color(0xFFCFC6EE),
    ),
    // ---- Yıldız sandığı ödülleri ----
    ShelfSkin(
      id: 'gold',
      price: 0,
      wood: Color(0xFFD9A62E),
      woodDark: Color(0xFF9C6F0E),
      slot: Color(0xFFFFFAEB),
      slotShadow: Color(0xFFF1DCA2),
      chestStars: 30,
    ),
    ShelfSkin(
      id: 'royal',
      price: 0,
      wood: Color(0xFF8E2F4F),
      woodDark: Color(0xFF55182C),
      slot: Color(0xFFFFF3F6),
      slotShadow: Color(0xFFEBC2CF),
      chestStars: 60,
    ),
  ];

  static const List<FloorSkin> floors = [
    FloorSkin(
      id: 'cream',
      price: 0,
      base: Color(0xFFFFF3DE),
      tile: Color(0xFFFCEBD0),
    ),
    FloorSkin(
      id: 'mint',
      price: 120,
      base: Color(0xFFEFF8F1),
      tile: Color(0xFFDDF0E2),
    ),
    FloorSkin(
      id: 'sky',
      price: 120,
      base: Color(0xFFEEF5FC),
      tile: Color(0xFFDCE9F7),
    ),
    FloorSkin(
      id: 'rose',
      price: 200,
      base: Color(0xFFFDF0F2),
      tile: Color(0xFFF8DDE2),
    ),
    FloorSkin(
      id: 'checker',
      price: 300,
      base: Color(0xFFFFF8EE),
      tile: Color(0xFFE9D6BC),
    ),
    // ---- Yıldız sandığı ödülleri ----
    FloorSkin(
      id: 'market',
      price: 0,
      base: Color(0xFFF4FAEF),
      tile: Color(0xFFD2E8C4),
      chestStars: 18,
    ),
    FloorSkin(
      id: 'marble',
      price: 0,
      base: Color(0xFFF7F6F3),
      tile: Color(0xFFE2DED6),
      chestStars: 45,
    ),
  ];

  static ShelfSkin shelfById(String id) =>
      shelves.firstWhere((s) => s.id == id, orElse: () => shelves.first);

  static FloorSkin floorById(String id) =>
      floors.firstWhere((f) => f.id == id, orElse: () => floors.first);
}
