import 'package:flutter/material.dart';

import '../core/constants/app_assets.dart';
import '../core/constants/app_colors.dart';
import '../core/l10n/strings.dart';
import 'ui/game_button.dart';
import 'ui/pixel_image.dart';

Future<void> showHowToPlay(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => const _HowToPlayDialog(),
  );
}

class _HowToPlayDialog extends StatelessWidget {
  const _HowToPlayDialog();

  @override
  Widget build(BuildContext context) {
    final s = context.s;

    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s.howTitle,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 18),
              _Rule(
                leading: const PixelImage(
                  AppAssets.panda1,
                  width: 40,
                  height: 45,
                ),
                title: s.rule1Title,
                body: s.rule1Body,
              ),
              _Rule(
                leading: const PixelImage(
                  AppAssets.banana,
                  width: 40,
                  height: 40,
                ),
                title: s.rule2Title,
                body: s.rule2Body,
              ),
              _Rule(
                leading: Stack(
                  alignment: Alignment.center,
                  children: [
                    const PixelImage(
                      AppAssets.detergent,
                      width: 40,
                      height: 40,
                    ),
                    Icon(
                      Icons.block_rounded,
                      size: 40,
                      color: AppColors.danger.withValues(alpha: 0.85),
                    ),
                  ],
                ),
                title: s.rule3Title,
                body: s.rule3Body,
              ),
              _Rule(
                leading: const Icon(
                  Icons.local_fire_department_rounded,
                  size: 40,
                  color: AppColors.warning,
                ),
                title: s.rule4Title,
                body: s.rule4Body,
              ),
              _Rule(
                leading: const Icon(
                  Icons.hourglass_bottom_rounded,
                  size: 36,
                  color: AppColors.info,
                ),
                title: s.rule5Title,
                body: s.rule5Body,
              ),
              _Rule(
                leading: const Icon(
                  Icons.workspace_premium_rounded,
                  size: 38,
                  color: AppColors.accentDark,
                ),
                title: s.rule6Title,
                body: s.rule6Body,
              ),
              const SizedBox(height: 12),
              GameButton.green(
                label: s.gotIt,
                height: 50,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  final Widget leading;
  final String title;
  final String body;

  const _Rule({required this.leading, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder, width: 2),
            ),
            child: leading,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: const TextStyle(
                    color: AppColors.inkSoft,
                    fontSize: 13,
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
