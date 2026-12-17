import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../core/constants/app_colors.dart';
import '../core/l10n/strings.dart';
import '../models/buff.dart';
import '../models/progression.dart';

/// Tur öncesi güçlendirici seçimi (sayılı rozetli kare düğmeler).
class BuffPicker extends StatelessWidget {
  const BuffPicker({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final controller = context.watch<GameController>();
    final hasAny = controller.buffCounts.values.any((c) => c > 0);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.shelfWood,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.shelfWoodDark, width: 3),
        boxShadow: const [
          BoxShadow(color: AppColors.shelfWoodDark, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.activeBoosts,
            style: const TextStyle(
              color: AppColors.cream,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final b in BuffType.values) ...[
                if (b != BuffType.values.first) const SizedBox(width: 8),
                Expanded(
                  child: _BuffToggle(
                    buff: b,
                    count: controller.buffCounts[b] ?? 0,
                    selected: controller.selectedBuffs.contains(b),
                    lockedLevel: controller.buffUnlocked(b)
                        ? null
                        : Unlockable.forBuff(b)?.level,
                    label: s.buffName(b),
                    onTap: () => controller.toggleBuff(b),
                  ),
                ),
              ],
            ],
          ),
          if (!hasAny) ...[
            const SizedBox(height: 8),
            Text(
              s.noBoosts,
              style: TextStyle(
                color: AppColors.cream.withValues(alpha: 0.85),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BuffToggle extends StatelessWidget {
  final BuffType buff;
  final int count;
  final bool selected;
  final int? lockedLevel;
  final String label;
  final VoidCallback onTap;

  const _BuffToggle({
    required this.buff,
    required this.count,
    required this.selected,
    required this.lockedLevel,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final locked = lockedLevel != null;
    final enabled = count > 0 && !locked;

    return Semantics(
      button: true,
      selected: selected,
      label: '$label, $count',
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.45,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: double.infinity,
                height: 58,
                decoration: BoxDecoration(
                  color: selected ? buff.color : AppColors.shelfSlot,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: selected ? Colors.white : AppColors.shelfWoodDark,
                    width: selected ? 3 : 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      locked ? Icons.lock_rounded : buff.icon,
                      color: locked
                          ? AppColors.inkMuted
                          : (selected ? Colors.white : buff.color),
                      size: 24,
                    ),
                    const SizedBox(height: 2),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          locked ? 'Level $lockedLevel' : label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: selected ? Colors.white : AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!locked)
                Positioned(
                  top: -6,
                  right: -6,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    color: AppColors.ink,
                    child: Text(
                      '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
