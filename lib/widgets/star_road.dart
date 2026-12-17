import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../core/constants/app_colors.dart';
import '../core/l10n/strings.dart';
import '../models/progression.dart';
import 'reward_dialog.dart';
import 'ui/chest_icon.dart';

/// Toplam yıldızla açılan sandıkların yolu.
class StarRoad extends StatelessWidget {
  final int maxStars;

  const StarRoad({super.key, required this.maxStars});

  Future<void> _claim(BuildContext context, StarChest chest) async {
    final controller = context.read<GameController>();
    final s = S.of(controller.language);
    if (!await controller.claimChest(chest)) return;
    if (!context.mounted) return;

    final skinId = chest.shelfId ?? chest.floorId;
    await showRewardDialog(
      context,
      art: const ChestIcon(size: 84, open: true),
      title: s.chestTitle(chest.stars),
      subtitle: s.chestOpened,
      money: chest.money,
      tokens: chest.tokens,
      extra: [
        if (skinId != null) ...[
          const SizedBox(height: 12),
          Text(
            '${s.exclusiveSkin}: ${s.skinName(skinId)} '
            '(${chest.shelfId != null ? s.shelfSkins : s.floorSkins})',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.watch<GameController>();
    final stars = c.totalStars;
    final chests = StarChests.all;

    // Bir sonraki kapalı sandık için ipucu.
    StarChest? nextChest;
    for (final chest in chests) {
      if (stars < chest.stars) {
        nextChest = chest;
        break;
      }
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.cardBorder, width: 2),
        boxShadow: const [
          BoxShadow(color: AppColors.cardBorder, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                s.starRoad,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  color: AppColors.inkSoft,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.star_rounded,
                color: AppColors.accentDark,
                size: 18,
              ),
              const SizedBox(width: 2),
              Text(
                '$stars / $maxStars',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final n = chests.length;
              double xOf(int i) => w * (i + 0.5) / n;

              // Yıldız sayısını düğüm konumlarına parça parça eşle.
              var fill = 0.0;
              var prevStars = 0;
              var prevX = 0.0;
              for (var i = 0; i < n; i++) {
                final x = xOf(i);
                if (stars >= chests[i].stars) {
                  fill = x;
                } else {
                  final t = (stars - prevStars) / (chests[i].stars - prevStars);
                  fill = prevX + (x - prevX) * t.clamp(0.0, 1.0);
                  break;
                }
                prevStars = chests[i].stars;
                prevX = x;
              }
              if (stars >= chests.last.stars) fill = w;

              return SizedBox(
                height: 78,
                child: Stack(
                  children: [
                    // Yol
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 20,
                      child: Container(height: 8, color: AppColors.cardBorder),
                    ),
                    Positioned(
                      left: 0,
                      top: 20,
                      child: Container(
                        width: fill,
                        height: 8,
                        color: AppColors.accent,
                      ),
                    ),
                    for (var i = 0; i < n; i++)
                      Positioned(
                        left: xOf(i) - 30,
                        top: 0,
                        width: 60,
                        child: _ChestNode(
                          chest: chests[i],
                          reached: stars >= chests[i].stars,
                          claimed: c.chestClaimed(chests[i]),
                          openLabel: s.open,
                          onTap: () => _claim(context, chests[i]),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          if (nextChest != null)
            Text(
              s.chestNeed(nextChest.stars - stars),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.inkMuted,
              ),
            ),
        ],
      ),
    );
  }
}

class _ChestNode extends StatefulWidget {
  final StarChest chest;
  final bool reached;
  final bool claimed;
  final String openLabel;
  final VoidCallback onTap;

  const _ChestNode({
    required this.chest,
    required this.reached,
    required this.claimed,
    required this.openLabel,
    required this.onTap,
  });

  @override
  State<_ChestNode> createState() => _ChestNodeState();
}

class _ChestNodeState extends State<_ChestNode>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  bool get _ready => widget.reached && !widget.claimed;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _ChestNode oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (_ready) {
      if (!_bounce.isAnimating) _bounce.repeat(reverse: true);
    } else {
      _bounce
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: _ready,
      label: '${widget.chest.stars}',
      child: GestureDetector(
        onTap: _ready ? widget.onTap : null,
        child: Column(
          children: [
            AnimatedBuilder(
              animation: _bounce,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, -4 * Curves.easeOut.transform(_bounce.value)),
                child: child,
              ),
              child: ChestIcon(
                size: 46,
                open: widget.claimed,
                dimmed: !widget.reached,
              ),
            ),
            const SizedBox(height: 4),
            if (_ready)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                color: AppColors.primary,
                child: Text(
                  widget.openLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              )
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.claimed ? Icons.check_rounded : Icons.star_rounded,
                    size: 14,
                    color: widget.claimed
                        ? AppColors.success
                        : AppColors.accentDark,
                  ),
                  Text(
                    '${widget.chest.stars}',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      color: widget.reached
                          ? AppColors.ink
                          : AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
