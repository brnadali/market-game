import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/l10n/strings.dart';
import '../models/progression.dart';
import 'ui/currency_chip.dart';
import 'ui/game_button.dart';
import 'ui/overlay_card.dart';

class LevelCompleteScreen extends StatelessWidget {
  final int level;
  final int score;
  final int stars;
  final int moneyReward;
  final int tokenReward;
  final bool firstClear;
  final List<Unlockable> unlocks;
  final Chapter? newChapter;
  final bool isNewHighScore;
  final bool isLastLevel;
  final VoidCallback onNext;
  final VoidCallback onReplay;
  final VoidCallback onLevels;

  const LevelCompleteScreen({
    super.key,
    required this.level,
    required this.score,
    required this.stars,
    required this.moneyReward,
    required this.tokenReward,
    required this.firstClear,
    this.unlocks = const [],
    this.newChapter,
    required this.isNewHighScore,
    required this.isLastLevel,
    required this.onNext,
    required this.onReplay,
    required this.onLevels,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.s;

    return OverlayCard(
      icon: isLastLevel ? Icons.workspace_premium_rounded : Icons.flag_rounded,
      color: AppColors.fresh,
      title: isLastLevel ? s.congrats : s.levelDone(level),
      subtitle: isLastLevel ? s.allLevelsDone : s.happyCustomers,
      children: [
        Center(child: StarRow(stars: stars, animate: true)),
        const SizedBox(height: 14),
        if (isNewHighScore) const NewRecordBanner(),
        OverlayStat(
          label: s.score,
          value: '$score',
          icon: Icons.star_rounded,
          color: AppColors.accentDark,
          big: true,
        ),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            Text(
              s.reward,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: AppColors.inkSoft,
              ),
            ),
            CurrencyChip(type: CurrencyType.money, amount: moneyReward),
            if (tokenReward > 0)
              CurrencyChip(type: CurrencyType.token, amount: tokenReward),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          firstClear ? s.firstClearBonus : s.replayRewardNote,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.inkSoft,
          ),
        ),
        if (newChapter != null) ...[
          const SizedBox(height: 14),
          _NewChapterBanner(chapter: newChapter!),
        ],
        if (unlocks.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            s.newlyUnlocked,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final u in unlocks)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.tokenBg,
                    border: Border.all(color: AppColors.accentDark, width: 2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(u.icon, size: 16, color: AppColors.accentDark),
                      const SizedBox(width: 4),
                      Text(
                        s.unlockName(u),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 18),
        if (!isLastLevel) ...[
          GameButton.green(
            label: s.nextLevel,
            icon: Icons.arrow_forward_rounded,
            onPressed: onNext,
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: GameButton.light(
                label: s.replay,
                icon: Icons.refresh_rounded,
                fontSize: 15,
                height: 50,
                onPressed: onReplay,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GameButton.light(
                label: s.levels,
                icon: Icons.grid_view_rounded,
                fontSize: 15,
                height: 50,
                onPressed: onLevels,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _NewChapterBanner extends StatelessWidget {
  final Chapter chapter;

  const _NewChapterBanner({required this.chapter});

  @override
  Widget build(BuildContext context) {
    final s = context.s;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: chapter.awning,
        border: Border(bottom: BorderSide(color: chapter.awningDark, width: 4)),
      ),
      child: Row(
        children: [
          Icon(chapter.icon, color: Colors.white, size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.newChapter,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  s.chapterName(chapter.id),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
