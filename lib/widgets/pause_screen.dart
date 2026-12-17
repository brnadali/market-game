import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/l10n/strings.dart';
import 'ui/game_button.dart';
import 'ui/overlay_card.dart';

class PauseScreen extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onMenu;

  const PauseScreen({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.s;

    return OverlayCard(
      icon: Icons.pause_rounded,
      color: AppColors.info,
      title: s.paused,
      subtitle: s.pausedSub,
      children: [
        GameButton.green(
          label: s.resume,
          icon: Icons.play_arrow_rounded,
          onPressed: onResume,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: GameButton.light(
                label: s.restart,
                icon: Icons.refresh_rounded,
                fontSize: 15,
                height: 50,
                onPressed: onRestart,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GameButton.light(
                label: s.menu,
                icon: Icons.home_rounded,
                fontSize: 15,
                height: 50,
                onPressed: onMenu,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
