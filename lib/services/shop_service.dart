import 'package:shared_preferences/shared_preferences.dart';

import '../models/buff.dart';

/// Satın alınan kozmetikler ve güçlendirici envanteri.
class ShopService {
  ShopService._();

  static const _ownedShelvesKey = 'shop_owned_shelves';
  static const _ownedFloorsKey = 'shop_owned_floors';
  static const _equippedShelfKey = 'shop_equipped_shelf';
  static const _equippedFloorKey = 'shop_equipped_floor';
  static String _buffKey(BuffType b) => 'buff_count_${b.name}';

  static Future<Set<String>> getOwnedShelves() async {
    final prefs = await SharedPreferences.getInstance();
    return {'oak', ...?prefs.getStringList(_ownedShelvesKey)};
  }

  static Future<Set<String>> getOwnedFloors() async {
    final prefs = await SharedPreferences.getInstance();
    return {'cream', ...?prefs.getStringList(_ownedFloorsKey)};
  }

  static Future<void> saveOwnedShelves(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_ownedShelvesKey, ids.toList());
  }

  static Future<void> saveOwnedFloors(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_ownedFloorsKey, ids.toList());
  }

  static Future<String> getEquippedShelf() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_equippedShelfKey) ?? 'oak';
  }

  static Future<String> getEquippedFloor() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_equippedFloorKey) ?? 'cream';
  }

  static Future<void> setEquippedShelf(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_equippedShelfKey, id);
  }

  static Future<void> setEquippedFloor(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_equippedFloorKey, id);
  }

  static Future<Map<BuffType, int>> getBuffCounts() async {
    final prefs = await SharedPreferences.getInstance();
    return {for (final b in BuffType.values) b: prefs.getInt(_buffKey(b)) ?? 0};
  }

  static Future<void> saveBuffCount(BuffType b, int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_buffKey(b), count);
  }

  static Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_ownedShelvesKey);
    await prefs.remove(_ownedFloorsKey);
    await prefs.remove(_equippedShelfKey);
    await prefs.remove(_equippedFloorKey);
    for (final b in BuffType.values) {
      await prefs.remove(_buffKey(b));
    }
  }
}
