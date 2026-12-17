import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/strings.dart';
import 'game_button.dart';

/// Alt ekranlar için ortak başlık: geri butonu + başlık + opsiyonel sağ alan.
class ScreenHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const ScreenHeader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          GameIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: context.s.back,
            onPressed: () => Navigator.maybePop(context),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
                letterSpacing: 1.2,
              ),
            ),
          ),
          trailing ?? const SizedBox(width: 44),
        ],
      ),
    );
  }
}
