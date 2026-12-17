import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../core/constants/app_colors.dart';
import '../core/data/level_repository.dart';
import '../core/data/product_repository.dart';
import '../core/l10n/strings.dart';
import '../models/game_mode.dart';
import '../models/progression.dart';
import '../widgets/buff_picker.dart';
import '../widgets/ui/game_background.dart';
import '../widgets/ui/panel.dart';
import '../widgets/ui/screen_header.dart';
import 'game_screen.dart';
import 'level_select_screen.dart';

class ModeSelectionScreen extends StatelessWidget {
  const ModeSelectionScreen({super.key});

  Future<void> _openFreeMode(BuildContext context) async {
    context.read<GameController>().playClick();
    await context.read<GameController>().startFreeMode();
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const GameScreen()),
    );
  }

  Future<void> _openChallengeMode(BuildContext context) async {
    context.read<GameController>().playClick();
    await context.read<GameController>().startChallengeMode();
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const GameScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final s = context.s;

    final levelCount = LevelRepository.levels.length;
    final unlockedProducts = ProductRepository.products
        .where((p) => p.freeUnlockOrder <= controller.completedOrders)
        .length;
    final nextUnlocks =
        ProductRepository.products
            .map((p) => p.freeUnlockOrder)
            .where((o) => o > controller.completedOrders)
            .toList()
          ..sort();
    final freeLocked = !controller.isUnlocked(Unlockable.freeMode);
    final challengeLocked = !controller.isUnlocked(Unlockable.challengeMode);

    final freeSubtitle = nextUnlocks.isEmpty
        ? s.freeAllUnlocked
        : s.freeNextUnlock(nextUnlocks.first - controller.completedOrders);

    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: s.gameMode),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    const BuffPicker(),
                    const SizedBox(height: 18),
                    _ModeCard(
                      icon: Icons.flag_rounded,
                      color: AppColors.primary,
                      darkColor: AppColors.primaryDark,
                      title: s.levelModeTitle,
                      description: s.levelModeDesc(levelCount),
                      progressLabel: s.levelProgress(
                        controller.highestUnlockedLevel,
                        levelCount,
                      ),
                      progress: controller.highestUnlockedLevel / levelCount,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LevelSelectScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _ModeCard(
                      icon: Icons.all_inclusive_rounded,
                      color: AppColors.fresh,
                      darkColor: AppColors.freshDark,
                      title: s.freeModeTitle,
                      description:
                          '$freeSubtitle\n${s.recordValue(controller.highScores[GameMode.free] ?? 0)}',
                      progressLabel: s.productProgress(
                        unlockedProducts,
                        ProductRepository.products.length,
                      ),
                      progress:
                          unlockedProducts / ProductRepository.products.length,
                      lockedText: freeLocked
                          ? s.reachLevel(Unlockable.freeMode.level)
                          : null,
                      onTap: () => _openFreeMode(context),
                    ),
                    const SizedBox(height: 16),
                    _ModeCard(
                      icon: Icons.local_fire_department_rounded,
                      color: AppColors.info,
                      darkColor: AppColors.infoDark,
                      title: s.challengeTitle,
                      description: s.challengeDesc,
                      progressLabel: s.recordValue(
                        controller.highScores[GameMode.challenge] ?? 0,
                      ),
                      lockedText: challengeLocked
                          ? s.reachLevel(Unlockable.challengeMode.level)
                          : null,
                      onTap: () => _openChallengeMode(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color darkColor;
  final String title;
  final String description;
  final String progressLabel;
  final double? progress;
  final VoidCallback onTap;

  /// Doluysa mod kilitli; açıklama yerine bu yazar.
  final String? lockedText;

  const _ModeCard({
    required IconData icon,
    required Color color,
    required Color darkColor,
    required this.title,
    required String description,
    required String progressLabel,
    required this.onTap,
    this.progress,
    this.lockedText,
  }) : icon = lockedText == null ? icon : Icons.lock_rounded,
       color = lockedText == null ? color : const Color(0xFFBFAF9C),
       darkColor = lockedText == null ? darkColor : const Color(0xFF8D7C69),
       description = lockedText ?? description,
       progressLabel = lockedText == null ? progressLabel : '';

  @override
  Widget build(BuildContext context) {
    final locked = lockedText != null;

    return Semantics(
      button: !locked,
      label: title,
      child: GestureDetector(
        onTap: locked ? null : onTap,
        child: Panel(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 84,
                    color: color,
                    alignment: Alignment.center,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: darkColor.withValues(alpha: 0.35),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 32, color: Colors.white),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              color: darkColor,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            description,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.inkSoft,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (!locked)
                            Row(
                              children: [
                                if (progress != null) ...[
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(99),
                                      child: LinearProgressIndicator(
                                        value: progress!.clamp(0.0, 1.0),
                                        minHeight: 8,
                                        color: color,
                                        backgroundColor: color.withValues(
                                          alpha: 0.15,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                ],
                                Text(
                                  progressLabel,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.inkSoft,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(right: 10),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: 30,
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
