import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/l10n/strings.dart';
import '../models/game_mode.dart';
import 'ui/game_button.dart';
import 'ui/overlay_card.dart';

class GameOverScreen extends StatelessWidget {
  final GameMode mode;
  final int score;
  final int highScore;
  final int? targetScore;
  final int ordersCompleted;
  final int? customersLost;
  final bool isNewHighScore;
  final VoidCallback onRestart;
  final VoidCallback onMenu;

  const GameOverScreen({
    super.key,
    required this.mode,
    required this.score,
    required this.highScore,
    required this.targetScore,
    required this.ordersCompleted,
    required this.customersLost,
    required this.isNewHighScore,
    required this.onRestart,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final subtitle = targetScore != null
        ? s.pointsLeft((targetScore! - score).clamp(0, targetScore!))
        : s.timeUpSub;

    return OverlayCard(
      icon: Icons.timer_off_rounded,
      color: AppColors.primary,
      title: s.timeUp,
      subtitle: subtitle,
      children: [
        if (isNewHighScore) const NewRecordBanner(),
        OverlayStat(
          label: s.score,
          value: '$score',
          icon: Icons.star_rounded,
          color: AppColors.accentDark,
          big: true,
        ),
        OverlayStat(
          label: s.ordersDone,
          value: '$ordersCompleted',
          icon: Icons.shopping_basket_rounded,
          color: AppColors.freshDark,
        ),
        if (customersLost != null)
          OverlayStat(
            label: s.customersLost,
            value: '$customersLost',
            icon: Icons.directions_walk_rounded,
            color: AppColors.danger,
          ),
        OverlayStat(
          label: s.bestScore,
          value: '$highScore',
          icon: Icons.emoji_events_rounded,
          color: AppColors.inkSoft,
        ),
        const SizedBox(height: 8),
        GameButton.green(
          label: mode == GameMode.level ? s.tryAgain : s.playAgain,
          icon: Icons.refresh_rounded,
          onPressed: onRestart,
        ),
        const SizedBox(height: 12),
        GameButton.light(
          label: s.menu,
          icon: Icons.home_rounded,
          fontSize: 15,
          height: 50,
          onPressed: onMenu,
        ),
      ],
    );
  }
}
