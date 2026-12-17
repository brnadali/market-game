import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../core/constants/app_colors.dart';
import '../core/l10n/strings.dart';
import '../models/progression.dart';
import '../widgets/ui/currency_chip.dart';
import '../widgets/ui/game_background.dart';
import '../widgets/ui/game_button.dart';
import '../widgets/ui/screen_header.dart';

/// Günlük giriş, günlük görevler ve başarımlar.
class MissionsScreen extends StatefulWidget {
  const MissionsScreen({super.key});

  @override
  State<MissionsScreen> createState() => _MissionsScreenState();
}

class _MissionsScreenState extends State<MissionsScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    // Gece yarısı geçtiyse görevleri yenile.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<GameController>().refreshDay();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.watch<GameController>();

    final dailyReady =
        (c.canClaimLogin ? 1 : 0) + c.dailyQuests.where(c.questReady).length;
    final achReady = Achievements.all.where(c.achievementReady).length;

    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(
                title: s.missions,
                trailing: const SizedBox(width: 44),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CurrencyChip(type: CurrencyType.money, amount: c.money),
                  const SizedBox(width: 10),
                  CurrencyChip(type: CurrencyType.token, amount: c.tokens),
                ],
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: _Tab(
                        label: s.daily,
                        icon: Icons.today_rounded,
                        selected: _tab == 0,
                        badge: dailyReady,
                        onTap: () => setState(() => _tab = 0),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Tab(
                        label: s.achievements,
                        icon: Icons.emoji_events_rounded,
                        selected: _tab == 1,
                        badge: achReady,
                        onTap: () => setState(() => _tab = 1),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _tab == 0 ? const _DailyTab() : const _AchievementsTab(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================================================================
// GÜNLÜK
// ================================================================

class _DailyTab extends StatelessWidget {
  const _DailyTab();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.watch<GameController>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const LoginStreakPanel(),
        const SizedBox(height: 20),
        _SectionTitle(s.todaysQuests),
        for (final q in c.dailyQuests)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _TaskRow(
              icon: q.icon,
              title: s.questText(q),
              progress: c.questProgress(q),
              target: q.target,
              money: q.money,
              tokens: q.tokens,
              claimed: c.questClaimed(q),
              ready: c.questReady(q),
              onClaim: () => c.claimQuest(q),
            ),
          ),
        const SizedBox(height: 4),
        Text(
          s.questsRefresh,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.inkMuted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// 7 günlük giriş serisi. Menüdeki açılış penceresinde de kullanılır.
class LoginStreakPanel extends StatelessWidget {
  /// Ödül alındıktan sonra (örn. pencereyi kapatmak için).
  final VoidCallback? onClaimed;

  const LoginStreakPanel({super.key, this.onClaimed});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.watch<GameController>();
    final current = c.loginDay;
    final claimedToday = !c.canClaimLogin;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      decoration: BoxDecoration(
        color: AppColors.shelfWood,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.shelfWoodDark, width: 3),
        boxShadow: const [
          BoxShadow(color: AppColors.shelfWoodDark, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.dailyLogin,
            style: const TextStyle(
              color: AppColors.cream,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
          Text(
            s.loginSub,
            style: TextStyle(
              color: AppColors.cream.withValues(alpha: 0.85),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var d = 1; d <= LoginRewards.days.length; d++) ...[
                if (d > 1) const SizedBox(width: 5),
                Expanded(
                  child: _DayBox(
                    day: d,
                    reward: LoginRewards.days[d - 1],
                    done: d < current || (d == current && claimedToday),
                    today: d == current && !claimedToday,
                    big: d == LoginRewards.days.length,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          GameButton.green(
            label: claimedToday ? s.claimed : s.claim,
            icon: claimedToday ? Icons.check_rounded : Icons.redeem_rounded,
            height: 48,
            fontSize: 17,
            onPressed: claimedToday
                ? null
                : () async {
                    if (await c.claimLogin()) onClaimed?.call();
                  },
          ),
        ],
      ),
    );
  }
}

class _DayBox extends StatelessWidget {
  final int day;
  final (int, int) reward;
  final bool done;
  final bool today;
  final bool big;

  const _DayBox({
    required this.day,
    required this.reward,
    required this.done,
    required this.today,
    required this.big,
  });

  @override
  Widget build(BuildContext context) {
    final (money, tokens) = reward;
    final bg = today
        ? AppColors.accent
        : (done ? const Color(0xFFE3D2BC) : AppColors.shelfSlot);

    return SizedBox(
      height: 70,
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(
            color: today ? Colors.white : AppColors.shelfWoodDark,
            width: today ? 3 : 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Text(
              '$day',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 13,
                color: done ? AppColors.inkMuted : AppColors.ink,
              ),
            ),
            if (done)
              const Icon(
                Icons.check_rounded,
                color: AppColors.success,
                size: 20,
              )
            else
              Icon(
                big
                    ? Icons.redeem_rounded
                    : (money > 0
                          ? Icons.attach_money_rounded
                          : Icons.toll_rounded),
                size: 18,
                color: money > 0 && !big ? AppColors.money : AppColors.token,
              ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  big ? '$money+$tokens' : '${money > 0 ? money : tokens}',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                    color: done ? AppColors.inkMuted : AppColors.ink,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================================================================
// BAŞARIMLAR
// ================================================================

class _AchievementsTab extends StatelessWidget {
  const _AchievementsTab();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.watch<GameController>();

    // Alınabilenler üstte, alınmışlar en altta.
    int rank(AchievementDef a) =>
        c.achievementReady(a) ? 0 : (c.achievementClaimed(a) ? 2 : 1);
    final list = [...Achievements.all]
      ..sort((a, b) => rank(a).compareTo(rank(b)));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        for (final a in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _TaskRow(
              icon: a.icon,
              title: s.achievementTitle(a),
              subtitle: s.achievementDesc(a),
              progress: c.statValue(a.stat),
              target: a.target,
              money: a.money,
              tokens: a.tokens,
              claimed: c.achievementClaimed(a),
              ready: c.achievementReady(a),
              onClaim: () => c.claimAchievement(a),
            ),
          ),
      ],
    );
  }
}

// ================================================================
// ORTAK PARÇALAR
// ================================================================

class _TaskRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final int progress;
  final int target;
  final int money;
  final int tokens;
  final bool claimed;
  final bool ready;
  final VoidCallback onClaim;

  const _TaskRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.progress,
    required this.target,
    required this.money,
    required this.tokens,
    required this.claimed,
    required this.ready,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final value = (progress / target).clamp(0.0, 1.0);

    return Opacity(
      opacity: claimed ? 0.6 : 1,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: ready ? const Color(0xFFFFF8E1) : AppColors.card,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: ready ? AppColors.accentDark : AppColors.cardBorder,
            width: 2,
          ),
          boxShadow: const [
            BoxShadow(color: AppColors.cardBorder, offset: Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              color: claimed ? AppColors.success : AppColors.shelfWood,
              child: Icon(
                claimed ? Icons.check_rounded : icon,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14.5,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        color: AppColors.inkSoft,
                        fontSize: 12,
                      ),
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 8,
                          color: AppColors.cardBorder,
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: value,
                            child: Container(
                              color: value >= 1
                                  ? AppColors.success
                                  : AppColors.accent,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${progress.clamp(0, target)}/$target',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (money > 0) _RewardText(money: true, amount: money),
                    if (money > 0 && tokens > 0) const SizedBox(width: 8),
                    if (tokens > 0) _RewardText(money: false, amount: tokens),
                  ],
                ),
                const SizedBox(height: 6),
                _ClaimButton(
                  label: claimed ? s.claimed : s.claim,
                  enabled: ready,
                  onTap: onClaim,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RewardText extends StatelessWidget {
  final bool money;
  final int amount;

  const _RewardText({required this.money, required this.amount});

  @override
  Widget build(BuildContext context) {
    final color = money ? AppColors.money : AppColors.token;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          money ? Icons.attach_money_rounded : Icons.toll_rounded,
          size: 16,
          color: color,
        ),
        Text(
          '$amount',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w900,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class _ClaimButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _ClaimButton({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        constraints: const BoxConstraints(minWidth: 64),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: enabled ? AppColors.fresh : const Color(0xFFE6DACB),
          border: Border(
            bottom: BorderSide(
              color: enabled ? AppColors.freshDark : const Color(0xFFCDBEAC),
              width: 4,
            ),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: enabled ? Colors.white : AppColors.inkMuted,
            fontWeight: FontWeight.w900,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 0, 0, 10),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          color: AppColors.inkSoft,
          letterSpacing: 1.4,
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final int badge;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 46,
            decoration: BoxDecoration(
              color: selected ? AppColors.shelfWood : AppColors.card,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: selected
                    ? AppColors.shelfWoodDark
                    : AppColors.cardBorder,
                width: 3,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected ? AppColors.cream : AppColors.inkSoft,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                        color: selected ? AppColors.cream : AppColors.inkSoft,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (badge > 0)
            Positioned(top: -7, right: -5, child: CountBadge(count: badge)),
        ],
      ),
    );
  }
}

/// Alınabilir ödül sayısını gösteren kırmızı rozet.
class CountBadge extends StatelessWidget {
  final int count;

  const CountBadge({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 22),
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.danger,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

/// Menü açılışında günlük ödül penceresi.
Future<void> showDailyLoginDialog(BuildContext context) {
  final s = S.of(context.read<GameController>().language);

  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: s.dailyLogin,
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
    pageBuilder: (dialogContext, _, _) => Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  dialogContext.s.welcomeBack,
                  style: const TextStyle(
                    color: AppColors.cream,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    shadows: [
                      Shadow(
                        color: AppColors.shelfWoodDark,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                LoginStreakPanel(
                  onClaimed: () =>
                      Future.delayed(const Duration(milliseconds: 450), () {
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                        }
                      }),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
