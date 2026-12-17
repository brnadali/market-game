import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/l10n/strings.dart';
import 'ui/currency_chip.dart';
import 'ui/game_button.dart';

/// Sandık / giriş ödülü gibi kazanımları gösteren pencere.
Future<void> showRewardDialog(
  BuildContext context, {
  required Widget art,
  required String title,
  String? subtitle,
  int money = 0,
  int tokens = 0,
  List<Widget> extra = const [],
}) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: title,
    barrierColor: const Color(0x8C2B1A10),
    transitionDuration: const Duration(milliseconds: 260),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween(begin: 0.9, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        ),
        child: child,
      ),
    ),
    pageBuilder: (context, _, _) => _RewardCard(
      art: art,
      title: title,
      subtitle: subtitle,
      money: money,
      tokens: tokens,
      extra: extra,
    ),
  );
}

class _RewardCard extends StatelessWidget {
  final Widget art;
  final String title;
  final String? subtitle;
  final int money;
  final int tokens;
  final List<Widget> extra;

  const _RewardCard({
    required this.art,
    required this.title,
    required this.subtitle,
    required this.money,
    required this.tokens,
    required this.extra,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.s;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.shelfWoodDark, width: 4),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.shelfWoodDark,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: art),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.inkSoft,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (money > 0)
                        CurrencyChip(type: CurrencyType.money, amount: money),
                      if (tokens > 0)
                        CurrencyChip(type: CurrencyType.token, amount: tokens),
                    ],
                  ),
                  ...extra,
                  const SizedBox(height: 18),
                  GameButton.green(
                    label: s.great,
                    icon: Icons.check_rounded,
                    height: 52,
                    fontSize: 18,
                    onPressed: () => Navigator.of(context).pop(),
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
