import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../core/constants/app_colors.dart';
import '../core/l10n/strings.dart';
import '../models/game_mode.dart';
import '../widgets/customer_widget.dart';
import '../widgets/game_grid.dart';
import '../widgets/game_over_screen.dart';
import '../widgets/level_complete_screen.dart';
import '../widgets/order_bubble.dart';
import '../widgets/patience_bar.dart';
import '../widgets/pause_screen.dart';
import '../widgets/top_hud.dart';
import '../widgets/ui/game_background.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late final GameController _controller = context.read<GameController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Uygulama arka plana atılınca / telefon gelince oyunu duraklat.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _controller.pauseGame();
    }
  }

  void _goToMenu() {
    _controller.exitGame();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _goBack() {
    _controller.exitGame();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameController>(
      builder: (context, controller, _) {
        final inActiveRound = controller.isPlaying && !controller.isPaused;

        return PopScope(
          // Oyun sürerken geri tuşu önce oyunu duraklatır.
          canPop: !inActiveRound,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) {
              controller.exitGame();
            } else {
              controller.pauseGame();
            }
          },
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            // Ahşap kiriş üzerinde açık renkli status bar ikonları.
            value: SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: Colors.transparent,
              systemNavigationBarIconBrightness: Brightness.dark,
            ),
            child: Scaffold(
              body: GameBackground(
                child: Stack(
                  children: [
                    SafeArea(
                      top: false,
                      child: _GameBoard(controller: controller),
                    ),
                    _Overlay(
                      controller: controller,
                      onMenu: _goToMenu,
                      onLevels: _goBack,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ================================================================
// OYUN ALANI
// ================================================================

class _GameBoard extends StatelessWidget {
  final GameController controller;

  const _GameBoard({required this.controller});

  @override
  Widget build(BuildContext context) {
    final s = context.s;

    return Column(
      children: [
        TopHud(
          score: controller.score,
          targetScore: controller.targetScore,
          level: controller.currentLevel,
          timeLeft: controller.timeLeft,
          totalTime: controller.totalTime,
          combo: controller.combo,
          comboEnabled: controller.comboEnabled,
          mode: controller.currentMode,
          money: controller.money,
          tokens: controller.tokens,
          activeBuffs: controller.activeBuffs,
          shieldReady: controller.shieldReady,
          rushSeconds: controller.rushLeft,
          onPause: controller.pauseGame,
        ),

        // ----------------------------------------------------------
        // MÜŞTERİ + SİPARİŞ
        // ----------------------------------------------------------
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final hasPatience = controller.patienceEnabled;
                final customerSize =
                    (constraints.maxHeight * (hasPatience ? 0.7 : 0.85)).clamp(
                      56.0,
                      112.0,
                    );

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 380),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(-0.25, 0),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: SizedBox(
                        key: ValueKey(controller.orderSerial),
                        width: constraints.maxWidth,
                        height: constraints.maxHeight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.center,
                          child: SizedBox(
                            width: constraints.maxWidth,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                if (controller.currentCustomer != null)
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (controller.customerIsVip)
                                        const _VipBadge(),
                                      CustomerWidget(
                                        customer: controller.currentCustomer!,
                                        size: customerSize,
                                      ),
                                      if (hasPatience) ...[
                                        const SizedBox(height: 4),
                                        PatienceBar(
                                          patience: controller.patience,
                                          width: customerSize,
                                        ),
                                      ],
                                    ],
                                  ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: OrderBubble(
                                    order: controller.currentOrder,
                                    forbiddenProduct:
                                        controller.forbiddenProduct,
                                    orderLabel: s.order,
                                    dontTouchLabel: s.dontTouch,
                                    vip: controller.customerIsVip,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (controller.lastEvent != null)
                      Positioned(
                        left: 0,
                        right: 0,
                        top: -4,
                        child: _EventBanner(
                          key: ValueKey(controller.eventSerial),
                          event: controller.lastEvent!,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),

        // ----------------------------------------------------------
        // RAF
        // ----------------------------------------------------------
        Expanded(
          flex: 7,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
            child: GameGrid(
              products: controller.visibleProducts,
              skin: controller.shelfSkin,
              isPlaying: controller.isPlaying && !controller.isPaused,
              onProductTap: controller.selectProduct,
              scoreDelta: () => controller.lastScoreDelta,
            ),
          ),
        ),
      ],
    );
  }
}

/// "Müşteri gitti! -3" / "Kalkan korudu!" şeridi; kendiliğinden kaybolur.
class _EventBanner extends StatelessWidget {
  final GameEvent event;

  const _EventBanner({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final s = context.s;

    final (String text, Color color, IconData icon) = switch (event) {
      GameEvent.customerLeft => (
        '${s.customerLeft}  -${GameController.patiencePenalty}',
        AppColors.danger,
        Icons.directions_walk_rounded,
      ),
      GameEvent.shieldUsed => (
        s.shieldUsed,
        const Color(0xFF7E57C2),
        Icons.shield_rounded,
      ),
      GameEvent.vipArrived => (
        s.vipArrived,
        AppColors.accentDark,
        Icons.workspace_premium_rounded,
      ),
      GameEvent.rushHour => (
        s.rushStarted,
        const Color(0xFFD84315),
        Icons.bolt_rounded,
      ),
    };

    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1600),
        builder: (context, t, child) {
          final opacity = t < 0.1 ? t / 0.1 : (t > 0.75 ? (1 - t) / 0.25 : 1.0);
          return Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Transform.translate(offset: Offset(0, -8 * t), child: child),
          );
        },
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(width: 6),
                Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// VIP müşterinin başındaki altın rozet.
class _VipBadge extends StatelessWidget {
  const _VipBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.fromLTRB(4, 1, 6, 1),
      decoration: BoxDecoration(
        color: AppColors.accent,
        border: Border.all(color: AppColors.accentDark, width: 2),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.workspace_premium_rounded, size: 14, color: AppColors.ink),
          SizedBox(width: 2),
          Text(
            'VIP',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 12,
              color: AppColors.ink,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// ÜST PENCERELER
// ================================================================

class _Overlay extends StatelessWidget {
  final GameController controller;
  final VoidCallback onMenu;
  final VoidCallback onLevels;

  const _Overlay({
    required this.controller,
    required this.onMenu,
    required this.onLevels,
  });

  @override
  Widget build(BuildContext context) {
    Widget? child;

    if (controller.gameOver) {
      child = GameOverScreen(
        key: const ValueKey('game_over'),
        mode: controller.currentMode,
        score: controller.score,
        highScore: controller.highScore,
        targetScore: controller.targetScore,
        ordersCompleted: controller.sessionOrders,
        customersLost: controller.patienceEnabled
            ? controller.customersLost
            : null,
        isNewHighScore: controller.isNewHighScore,
        onRestart: controller.restartCurrentMode,
        onMenu: onMenu,
      );
    } else if (controller.levelCompleted &&
        controller.currentMode == GameMode.level) {
      child = LevelCompleteScreen(
        key: const ValueKey('level_complete'),
        level: controller.currentLevel,
        score: controller.score,
        stars: controller.lastLevelStars,
        moneyReward: controller.lastLevelMoney,
        tokenReward: controller.lastLevelTokens,
        firstClear: controller.lastLevelFirstClear,
        unlocks: controller.lastUnlocks,
        newChapter: controller.lastNewChapter,
        isNewHighScore: controller.isNewHighScore,
        isLastLevel: controller.isLastLevel,
        onNext: controller.nextLevel,
        onReplay: controller.restartCurrentMode,
        onLevels: onLevels,
      );
    } else if (controller.isPaused) {
      child = PauseScreen(
        key: const ValueKey('pause'),
        onResume: controller.resumeGame,
        onRestart: controller.restartCurrentMode,
        onMenu: onMenu,
      );
    }

    return IgnorePointer(
      ignoring: child == null,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween(begin: 0.92, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
            ),
            child: child,
          ),
        ),
        child: child == null
            ? const SizedBox.expand(key: ValueKey('none'))
            : ColoredBox(
                key: child.key,
                color: const Color(0x8C2B1A10),
                child: SafeArea(child: SizedBox.expand(child: child)),
              ),
      ),
    );
  }
}
