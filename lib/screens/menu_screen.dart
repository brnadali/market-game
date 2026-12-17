import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../core/constants/app_colors.dart';
import '../core/data/customer_repository.dart';
import '../widgets/customer_widget.dart';
import '../widgets/how_to_play_dialog.dart';
import '../widgets/ui/currency_chip.dart';
import '../widgets/ui/game_background.dart';
import '../widgets/ui/game_button.dart';
import '../widgets/ui/panel.dart';
import '../core/l10n/strings.dart';
import '../models/game_mode.dart';
import 'missions_screen.dart';
import 'mode_selection_screen.dart';
import 'shop_screen.dart';
import 'settings_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  Future<void> _open(BuildContext context, Widget screen) async {
    final controller = context.read<GameController>();
    controller.playClick();
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    // Geri dönünce gün değişmiş olabilir.
    controller.refreshDay();
  }

  /// Kayıtlar yüklenince, günlük ödül alınmadıysa pencereyi bir kez aç.
  void _maybeShowDaily(GameController controller) {
    if (!controller.canClaimLogin || controller.loginPopupShown) return;
    controller.loginPopupShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) showDailyLoginDialog(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final s = context.s;

    _maybeShowDaily(controller);

    return Scaffold(
      body: GameBackground(
        child: Column(
          children: [
            // Tente status bar'ın altına kadar uzanır.
            SizedBox(height: MediaQuery.paddingOf(context).top),
            const Awning(height: 56),
            Expanded(
              child: SafeArea(
                top: false,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  CurrencyChip(
                                    type: CurrencyType.money,
                                    amount: controller.money,
                                  ),
                                  const SizedBox(width: 8),
                                  CurrencyChip(
                                    type: CurrencyType.token,
                                    amount: controller.tokens,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              const _TitleSign(),
                              const SizedBox(height: 20),
                              const _CustomerParade(),
                              const SizedBox(height: 20),
                              _RecordsPanel(controller: controller),
                              const SizedBox(height: 24),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 360,
                                ),
                                child: Column(
                                  children: [
                                    GameButton.green(
                                      label: s.play,
                                      icon: Icons.play_arrow_rounded,
                                      height: 64,
                                      fontSize: 24,
                                      onPressed: () => _open(
                                        context,
                                        const ModeSelectionScreen(),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: GameButton(
                                            label: s.shop,
                                            icon: Icons.storefront_rounded,
                                            color: AppColors.accent,
                                            shadowColor: AppColors.accentDark,
                                            textColor: AppColors.ink,
                                            fontSize: 15,
                                            onPressed: () => _open(
                                              context,
                                              const ShopScreen(),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Stack(
                                            clipBehavior: Clip.none,
                                            children: [
                                              GameButton(
                                                label: s.missions,
                                                icon: Icons.task_alt_rounded,
                                                color: AppColors.info,
                                                shadowColor: AppColors.infoDark,
                                                fontSize: 15,
                                                onPressed: () => _open(
                                                  context,
                                                  const MissionsScreen(),
                                                ),
                                              ),
                                              if (controller.claimableCount > 0)
                                                Positioned(
                                                  top: -8,
                                                  right: -6,
                                                  child: CountBadge(
                                                    count: controller
                                                        .claimableCount,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: GameButton.light(
                                            label: s.howToPlay,
                                            icon: Icons.help_outline_rounded,
                                            fontSize: 14,
                                            onPressed: () {
                                              controller.playClick();
                                              showHowToPlay(context);
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: GameButton.light(
                                            label: s.settings,
                                            icon: Icons.settings_rounded,
                                            fontSize: 14,
                                            onPressed: () => _open(
                                              context,
                                              const SettingsScreen(),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TitleSign extends StatelessWidget {
  const _TitleSign();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.shelfWood,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.shelfWoodDark, width: 4),
            boxShadow: const [
              BoxShadow(color: AppColors.shelfWoodDark, offset: Offset(0, 6)),
            ],
          ),
          child: const Column(
            children: [
              Text(
                'MARKET',
                style: TextStyle(
                  fontSize: 40,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  color: AppColors.cream,
                  letterSpacing: 4,
                  shadows: [
                    Shadow(
                      color: AppColors.shelfWoodDark,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2),
              Text(
                'GAME',
                style: TextStyle(
                  fontSize: 22,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  color: AppColors.accent,
                  letterSpacing: 10,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          context.s.tagline,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.inkSoft,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Menüde sırayla zıplayan müşteriler.
class _CustomerParade extends StatefulWidget {
  const _CustomerParade();

  @override
  State<_CustomerParade> createState() => _CustomerParadeState();
}

class _CustomerParadeState extends State<_CustomerParade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customers = CustomerRepository.customers;

    return SizedBox(
      height: 72,
      child: AnimatedBuilder(
        animation: _anim,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < customers.length; i++)
                Builder(
                  builder: (context) {
                    final phase = (_anim.value + i / customers.length) % 1.0;
                    final bob = max(0.0, sin(phase * pi * 2)) * 8;
                    final frame = phase < 0.5 ? 0 : 1;
                    final frames = customers[i].idleFrames;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Transform.translate(
                        offset: Offset(0, -bob),
                        child: CustomerSprite(
                          frame: frames[frame % frames.length],
                          size: 64,
                        ),
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Mod başına rekorlar + toplam yıldız.
class _RecordsPanel extends StatelessWidget {
  final GameController controller;

  const _RecordsPanel({required this.controller});

  @override
  Widget build(BuildContext context) {
    final s = context.s;

    Widget cell(String label, String value, IconData icon, Color color) {
      return Expanded(
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: AppColors.inkMuted,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      );
    }

    Widget divider() =>
        Container(width: 2, height: 40, color: AppColors.cardBorder);

    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Row(
        children: [
          cell(
            'LEVEL',
            '${controller.totalStars}',
            Icons.star_rounded,
            AppColors.accentDark,
          ),
          divider(),
          cell(
            s.freeShort,
            '${controller.highScores[GameMode.free] ?? 0}',
            Icons.all_inclusive_rounded,
            AppColors.fresh,
          ),
          divider(),
          cell(
            s.challengeTitle,
            '${controller.highScores[GameMode.challenge] ?? 0}',
            Icons.local_fire_department_rounded,
            AppColors.info,
          ),
        ],
      ),
    );
  }
}
