import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

enum CurrencyType { money, token }

class CurrencyChip extends StatelessWidget {
  final CurrencyType type;
  final int amount;
  final bool compact;

  const CurrencyChip({
    super.key,
    required this.type,
    required this.amount,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isMoney = type == CurrencyType.money;
    final fg = isMoney ? AppColors.money : AppColors.token;
    final bg = isMoney ? AppColors.moneyBg : AppColors.tokenBg;

    return Container(
      padding: EdgeInsets.fromLTRB(4, 4, compact ? 8 : 12, 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.25), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 20 : 24,
            height: compact ? 20 : 24,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            child: Icon(
              isMoney ? Icons.attach_money_rounded : Icons.toll_rounded,
              size: compact ? 14 : 16,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$amount',
            style: TextStyle(
              fontSize: compact ? 13 : 15,
              fontWeight: FontWeight.w900,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
