import 'package:flutter/material.dart';

/// Market temalı tek renk paleti. Tüm ekranlar buradan beslenir.
class AppColors {
  AppColors._();

  // ------------------------------------------------------------
  // BACKGROUND
  // ------------------------------------------------------------
  static const Color background = Color(0xFFFFF3DE);
  static const Color backgroundTile = Color(0xFFFCEBD0);

  // ------------------------------------------------------------
  // TEXT
  // ------------------------------------------------------------
  static const Color ink = Color(0xFF3B2618);
  static const Color inkSoft = Color(0xFF7A5A43);
  static const Color inkMuted = Color(0xFFA88B72);

  // ------------------------------------------------------------
  // SURFACES
  // ------------------------------------------------------------
  static const Color card = Color(0xFFFFFCF6);
  static const Color cardBorder = Color(0xFFEBD3B0);
  static const Color cream = Color(0xFFFFF7EA);

  // ------------------------------------------------------------
  // BRAND
  // ------------------------------------------------------------
  // Market tentesi kırmızısı
  static const Color primary = Color(0xFFE4572E);
  static const Color primaryDark = Color(0xFFB23C1A);

  // Taze ürün yeşili
  static const Color fresh = Color(0xFF4CAF50);
  static const Color freshDark = Color(0xFF2E7D32);

  // Fiyat etiketi sarısı
  static const Color accent = Color(0xFFFFC23D);
  static const Color accentDark = Color(0xFFD9961A);

  // Mavi (challenge / bilgi)
  static const Color info = Color(0xFF3D8BD9);
  static const Color infoDark = Color(0xFF24609E);

  // ------------------------------------------------------------
  // SHELF (oyun grid'i)
  // ------------------------------------------------------------
  static const Color shelfWood = Color(0xFFC4824A);
  static const Color shelfWoodDark = Color(0xFF8E5528);
  static const Color shelfSlot = Color(0xFFFFF4E2);
  static const Color shelfSlotShadow = Color(0xFFE9CDA6);

  // ------------------------------------------------------------
  // FEEDBACK
  // ------------------------------------------------------------
  static const Color success = Color(0xFF43A047);
  static const Color danger = Color(0xFFE53935);
  static const Color warning = Color(0xFFFB8C00);

  // ------------------------------------------------------------
  // CURRENCY
  // ------------------------------------------------------------
  static const Color money = Color(0xFF2E9E4F);
  static const Color moneyBg = Color(0xFFE3F4E6);
  static const Color token = Color(0xFFD98A00);
  static const Color tokenBg = Color(0xFFFFF0CC);
}
