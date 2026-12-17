import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../core/constants/app_assets.dart';
import '../core/constants/app_colors.dart';
import '../core/data/cosmetic_repository.dart';
import '../core/l10n/strings.dart';
import '../models/buff.dart';
import '../models/cosmetic.dart';
import '../models/progression.dart';
import '../widgets/ui/currency_chip.dart';
import '../widgets/ui/game_background.dart';
import '../widgets/ui/pixel_image.dart';
import '../widgets/ui/screen_header.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  int _tab = 0;

  void _toast(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          duration: const Duration(milliseconds: 1200),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _run(
    Future<bool> Function() action, {
    bool buying = true,
  }) async {
    final s = S.of(context.read<GameController>().language);
    final ok = await action();
    if (!mounted) return;
    if (!ok) {
      _toast(s.notEnough);
    } else if (buying) {
      _toast(s.bought);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.watch<GameController>();

    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: s.shop, trailing: const SizedBox(width: 44)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CurrencyChip(type: CurrencyType.money, amount: c.money),
                    const SizedBox(width: 10),
                    CurrencyChip(type: CurrencyType.token, amount: c.tokens),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: _TabPlank(
                        label: s.cosmetics,
                        icon: Icons.palette_rounded,
                        selected: _tab == 0,
                        onTap: () => setState(() => _tab = 0),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TabPlank(
                        label: s.boosts,
                        icon: Icons.bolt_rounded,
                        selected: _tab == 1,
                        onTap: () => setState(() => _tab = 1),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _tab == 0
                    ? _CosmeticsTab(
                        onBuyShelf: (skin) => _run(
                          () => c.buyShelf(skin),
                          buying: !c.ownedShelves.contains(skin.id),
                        ),
                        onBuyFloor: (skin) => _run(
                          () => c.buyFloor(skin),
                          buying: !c.ownedFloors.contains(skin.id),
                        ),
                      )
                    : _BoostsTab(onBuy: (b) => _run(() => c.buyBuff(b))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================================================================
// SEKMELER
// ================================================================

class _TabPlank extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TabPlank({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 46,
        decoration: BoxDecoration(
          color: selected ? AppColors.shelfWood : AppColors.card,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: selected ? AppColors.shelfWoodDark : AppColors.cardBorder,
            width: 3,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? AppColors.cream : AppColors.inkSoft,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
                color: selected ? AppColors.cream : AppColors.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 18, 0, 10),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          color: AppColors.inkSoft,
          letterSpacing: 1.4,
        ),
      ),
    );
  }
}

class _CosmeticsTab extends StatelessWidget {
  final ValueChanged<ShelfSkin> onBuyShelf;
  final ValueChanged<FloorSkin> onBuyFloor;

  const _CosmeticsTab({required this.onBuyShelf, required this.onBuyFloor});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.watch<GameController>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            s.cosmeticsHint,
            style: const TextStyle(color: AppColors.inkSoft, fontSize: 13),
          ),
        ),
        _SectionTitle(s.shelfSkins),
        _TwoColumn(
          children: [
            for (final skin in CosmeticRepository.shelves)
              _ItemCard(
                preview: _ShelfPreview(skin: skin),
                name: s.skinName(skin.id),
                price: skin.price,
                chestStars: skin.chestStars,
                owned: c.ownedShelves.contains(skin.id),
                equipped: c.equippedShelf == skin.id,
                onTap: () => onBuyShelf(skin),
              ),
          ],
        ),
        _SectionTitle(s.floorSkins),
        _TwoColumn(
          children: [
            for (final skin in CosmeticRepository.floors)
              _ItemCard(
                preview: _FloorPreview(skin: skin),
                name: s.skinName(skin.id),
                price: skin.price,
                chestStars: skin.chestStars,
                owned: c.ownedFloors.contains(skin.id),
                equipped: c.equippedFloor == skin.id,
                onTap: () => onBuyFloor(skin),
              ),
          ],
        ),
      ],
    );
  }
}

class _TwoColumn extends StatelessWidget {
  final List<Widget> children;

  const _TwoColumn({required this.children});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += 2) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: children[i]),
              const SizedBox(width: 12),
              Expanded(
                child: i + 1 < children.length
                    ? children[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

/// Önizleme + isim + fiyat etiketi.
class _ItemCard extends StatelessWidget {
  final Widget preview;
  final String name;
  final int price;
  final int? chestStars;
  final bool owned;
  final bool equipped;
  final VoidCallback onTap;

  const _ItemCard({
    required this.preview,
    required this.name,
    required this.price,
    required this.chestStars,
    required this.owned,
    required this.equipped,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.s;

    final Widget tag;
    if (equipped) {
      tag = _PriceTag(
        color: AppColors.fresh,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_rounded, color: Colors.white, size: 16),
            const SizedBox(width: 4),
            Flexible(child: _TagText(s.equipped)),
          ],
        ),
      );
    } else if (owned) {
      tag = _PriceTag(color: AppColors.info, child: _TagText(s.equip));
    } else if (chestStars != null) {
      tag = _PriceTag(
        color: AppColors.inkMuted,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_rounded, color: Colors.white, size: 14),
            const SizedBox(width: 3),
            Flexible(child: _TagText(s.fromChest(chestStars!))),
          ],
        ),
      );
    } else if (price == 0) {
      tag = _PriceTag(color: AppColors.info, child: _TagText(s.equip));
    } else {
      tag = _PriceTag(
        color: AppColors.accent,
        textDark: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.attach_money_rounded,
              color: AppColors.ink,
              size: 16,
            ),
            _TagText('$price', dark: true),
          ],
        ),
      );
    }

    final lockedChest = chestStars != null && !owned;

    return GestureDetector(
      onTap: equipped || lockedChest ? null : onTap,
      child: Column(
        children: [
          AspectRatio(aspectRatio: 1.6, child: preview),
          const SizedBox(height: 6),
          Text(
            name,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
          ),
          const SizedBox(height: 4),
          tag,
        ],
      ),
    );
  }
}

class _TagText extends StatelessWidget {
  final String text;
  final bool dark;

  const _TagText(this.text, {this.dark = false});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        style: TextStyle(
          color: dark ? AppColors.ink : Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 13,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

/// Markette fiyat etiketi: sol ucu çentikli, delikli.
class _PriceTag extends StatelessWidget {
  final Color color;
  final Widget child;
  final bool textDark;

  const _PriceTag({
    required this.color,
    required this.child,
    this.textDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TagPainter(color),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 6, 12, 6),
        child: child,
      ),
    );
  }
}

class _TagPainter extends CustomPainter {
  final Color color;

  const _TagPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    const notch = 10.0;
    final path = Path()
      ..moveTo(notch, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(notch, size.height)
      ..lineTo(0, size.height / 2)
      ..close();

    canvas.drawPath(
      path.shift(const Offset(0, 3)),
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawCircle(
      Offset(notch + 2, size.height / 2),
      3,
      Paint()..color = AppColors.background,
    );
  }

  @override
  bool shouldRepaint(covariant _TagPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _ShelfPreview extends StatelessWidget {
  final ShelfSkin skin;

  const _ShelfPreview({required this.skin});

  static const _items = [AppAssets.banana, AppAssets.milkBottle];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
      decoration: BoxDecoration(
        color: skin.wood,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: skin.woodDark, width: 3),
        boxShadow: [
          BoxShadow(color: skin.woodDark, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                for (var i = 0; i < 2; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: skin.woodDark, width: 2),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [skin.slotShadow, skin.slot, skin.slot],
                          stops: const [0, 0.25, 1],
                        ),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: PixelImage(_items[i]),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            height: 6,
            margin: const EdgeInsets.only(top: 5),
            color: skin.woodDark,
          ),
        ],
      ),
    );
  }
}

class _FloorPreview extends StatelessWidget {
  final FloorSkin skin;

  const _FloorPreview({required this.skin});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: skin.base,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder, width: 3),
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(painter: _MiniFloorPainter(skin.tile)),
    );
  }
}

class _MiniFloorPainter extends CustomPainter {
  final Color tile;

  const _MiniFloorPainter(this.tile);

  @override
  void paint(Canvas canvas, Size size) {
    const t = 22.0;
    final p = Paint()..color = tile;
    for (var y = 0; y * t < size.height; y++) {
      for (var x = 0; x * t < size.width; x++) {
        if ((x + y).isEven) continue;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x * t + 1, y * t + 1, t - 2, t - 2),
            const Radius.circular(4),
          ),
          p,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MiniFloorPainter oldDelegate) =>
      oldDelegate.tile != tile;
}

// ================================================================
// GÜÇLENDİRİCİLER
// ================================================================

class _BoostsTab extends StatelessWidget {
  final ValueChanged<BuffType> onBuy;

  const _BoostsTab({required this.onBuy});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.watch<GameController>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Text(
          s.boostsHint,
          style: const TextStyle(color: AppColors.inkSoft, fontSize: 13),
        ),
        const SizedBox(height: 14),
        for (final b in BuffType.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _BoostRow(
              buff: b,
              name: s.buffName(b),
              desc: s.buffDesc(b),
              stock: s.inStock(c.buffCounts[b] ?? 0),
              lockedLevel: c.buffUnlocked(b)
                  ? null
                  : Unlockable.forBuff(b)?.level,
              onBuy: () => onBuy(b),
            ),
          ),
      ],
    );
  }
}

class _BoostRow extends StatelessWidget {
  final BuffType buff;
  final String name;
  final String desc;
  final String stock;
  final int? lockedLevel;
  final VoidCallback onBuy;

  const _BoostRow({
    required this.buff,
    required this.name,
    required this.desc,
    required this.stock,
    required this.lockedLevel,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.cardBorder, width: 2),
        boxShadow: const [
          BoxShadow(color: AppColors.cardBorder, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: buff.color,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.black26, width: 2),
            ),
            child: Icon(buff.icon, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(
                    color: AppColors.inkSoft,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stock,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (lockedLevel != null)
            _PriceTag(
              color: AppColors.inkMuted,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_rounded, color: Colors.white, size: 14),
                  const SizedBox(width: 3),
                  _TagText('Level $lockedLevel'),
                ],
              ),
            )
          else
            GestureDetector(
              onTap: onBuy,
              child: _PriceTag(
                color: AppColors.token,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.toll_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 3),
                    _TagText('${buff.price}'),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
