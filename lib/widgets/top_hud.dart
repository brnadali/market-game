import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/l10n/strings.dart';
import '../models/buff.dart';
import '../models/game_mode.dart';

// HUD paleti: ahşap kiriş + market kara tahtası.
const _wood = Color(0xFFB8743F);
const _woodDark = Color(0xFF7C4A22);
const _woodLight = Color(0xFFD39A62);
const _board = Color(0xFF2F4A3A);
const _boardDark = Color(0xFF223629);
const _chalk = Color(0xFFF4F1E6);
const _chalkDim = Color(0xFF9FB5A6);
const _chalkYellow = Color(0xFFFFD166);
const _chalkRed = Color(0xFFFF8A7A);
const _chalkBlue = Color(0xFF9AD1FF);

class TopHud extends StatelessWidget {
  final int score;
  final int? targetScore;
  final int level;
  final int timeLeft;
  final int totalTime;
  final int combo;
  final bool comboEnabled;
  final GameMode mode;
  final int money;
  final int tokens;
  final Set<BuffType> activeBuffs;
  final bool shieldReady;

  /// Yoğun saatin kalan saniyesi (0 = yok).
  final int rushSeconds;
  final VoidCallback onPause;

  const TopHud({
    super.key,
    required this.score,
    required this.targetScore,
    required this.level,
    required this.timeLeft,
    required this.totalTime,
    required this.combo,
    required this.comboEnabled,
    required this.mode,
    required this.money,
    required this.tokens,
    required this.activeBuffs,
    required this.shieldReady,
    this.rushSeconds = 0,
    required this.onPause,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.s;

    final modeText = switch (mode) {
      GameMode.level => '${s.levelShort} $level',
      GameMode.free => s.freeShort,
      GameMode.challenge => s.challengeTitle,
    };

    final lowTime = timeLeft <= 10;

    return Column(
      children: [
        // ------------------------------------------------------
        // AHŞAP KİRİŞ
        // ------------------------------------------------------
        CustomPaint(
          painter: const _BeamPainter(),
          child: Padding(
            // Kiriş status bar'ın arkasına kadar uzanır.
            padding: EdgeInsets.fromLTRB(
              10,
              MediaQuery.paddingOf(context).top + 6,
              12,
              12,
            ),
            child: Row(
              children: [
                _PauseKnob(onTap: onPause, tooltip: s.pause),
                const SizedBox(width: 12),
                Text(
                  modeText,
                  style: const TextStyle(
                    color: _chalk,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    shadows: [Shadow(color: _woodDark, offset: Offset(0, 2))],
                  ),
                ),
                const SizedBox(width: 8),
                for (final b in activeBuffs)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Opacity(
                      opacity: b == BuffType.shield && !shieldReady ? 0.35 : 1,
                      child: Icon(b.icon, size: 18, color: _chalkYellow),
                    ),
                  ),
                const Spacer(),
                _Coin(
                  amount: money,
                  color: const Color(0xFF5BC47A),
                  icon: Icons.attach_money_rounded,
                ),
                const SizedBox(width: 12),
                _Coin(
                  amount: tokens,
                  color: const Color(0xFFF2B33D),
                  icon: Icons.toll_rounded,
                ),
              ],
            ),
          ),
        ),

        // ------------------------------------------------------
        // KARA TAHTA
        // ------------------------------------------------------
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: _board,
                  border: Border.all(color: _woodDark, width: 5),
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: const [
                    BoxShadow(color: Color(0x33000000), offset: Offset(0, 4)),
                  ],
                ),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                  decoration: BoxDecoration(
                    border: Border.all(color: _woodLight, width: 1.5),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _ChalkStat(
                            label: targetScore == null
                                ? s.score
                                : '${s.score} / ${s.target} $targetScore',
                            value: '$score',
                            valueColor: _chalk,
                            progress: targetScore == null
                                ? null
                                : (score / targetScore!).clamp(0.0, 1.0),
                            barColor: _chalkYellow,
                            trailing: comboEnabled && combo >= 2
                                ? _ComboMark(combo: combo)
                                : null,
                          ),
                        ),
                        Container(
                          width: 2,
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          color: _chalkDim.withValues(alpha: 0.5),
                        ),
                        Expanded(
                          child: _ChalkStat(
                            label: s.time,
                            value: _formatTime(timeLeft),
                            valueColor: lowTime ? _chalkRed : _chalk,
                            progress: totalTime <= 0
                                ? null
                                : (timeLeft / totalTime).clamp(0.0, 1.0),
                            barColor: lowTime ? _chalkRed : _chalkBlue,
                            blink: lowTime && timeLeft > 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Yoğun saat tabelası tahtanın alt kenarından sarkar.
              if (rushSeconds > 0)
                Positioned(
                  bottom: -16,
                  child: _RushStrip(seconds: rushSeconds),
                ),
            ],
          ),
        ),
      ],
    );
  }

  static String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final sec = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }
}

// ================================================================
// PARÇALAR
// ================================================================

/// Kirişin ahşap dokusu: düz kenar, alt dudak, damar çizgileri, çiviler.
class _BeamPainter extends CustomPainter {
  const _BeamPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final body = Rect.fromLTWH(0, 0, size.width, size.height - 4);
    canvas.drawRect(body, Paint()..color = _wood);

    // Alt dudak
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 6, size.width, 6),
      Paint()..color = _woodDark,
    );

    // Damarlar
    final grain = Paint()
      ..color = _woodDark.withValues(alpha: 0.18)
      ..strokeWidth = 1.5;
    for (final y in [0.22, 0.5, 0.78]) {
      final yy = body.height * y;
      canvas.drawLine(Offset(0, yy), Offset(size.width * 0.38, yy), grain);
      canvas.drawLine(
        Offset(size.width * 0.55, yy + 3),
        Offset(size.width, yy + 3),
        grain,
      );
    }

    // Üst ışık
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, 2),
      Paint()..color = _woodLight,
    );
  }

  @override
  bool shouldRepaint(covariant _BeamPainter oldDelegate) => false;
}

class _PauseKnob extends StatelessWidget {
  final VoidCallback onTap;
  final String tooltip;

  const _PauseKnob({required this.onTap, required this.tooltip});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: _woodDark,
            border: const Border(
              top: BorderSide(color: Color(0xFF5E3617), width: 3),
              bottom: BorderSide(color: _woodLight, width: 2),
            ),
          ),
          child: const Icon(Icons.pause_rounded, color: _chalk, size: 30),
        ),
      ),
    );
  }
}

class _Coin extends StatelessWidget {
  final int amount;
  final Color color;
  final IconData icon;

  const _Coin({required this.amount, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: _woodDark, width: 2),
          ),
          child: Icon(icon, size: 14, color: _woodDark),
        ),
        const SizedBox(width: 5),
        Text(
          '$amount',
          style: const TextStyle(
            color: _chalk,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            shadows: [Shadow(color: _woodDark, offset: Offset(0, 2))],
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _ChalkStat extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final double? progress;
  final Color barColor;
  final Widget? trailing;
  final bool blink;

  const _ChalkStat({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.barColor,
    this.progress,
    this.trailing,
    this.blink = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: _chalkDim,
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AnimatedOpacity(
              duration: const Duration(milliseconds: 250),
              opacity: blink && DateTime.now().second.isOdd ? 0.45 : 1,
              child: Text(
                value,
                style: TextStyle(
                  color: valueColor,
                  fontSize: 28,
                  height: 1.15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const Spacer(),
            ?trailing,
          ],
        ),
        const SizedBox(height: 4),
        _SegmentBar(value: progress ?? 0, color: barColor),
      ],
    );
  }
}

/// Tebeşirle çizilmiş gibi parçalı ilerleme çubuğu.
class _SegmentBar extends StatelessWidget {
  final double value;
  final Color color;

  const _SegmentBar({required this.value, required this.color});

  static const int _segments = 12;

  @override
  Widget build(BuildContext context) {
    final filled = (value * _segments).ceil().clamp(0, _segments);

    return SizedBox(
      height: 7,
      child: Row(
        children: [
          for (var i = 0; i < _segments; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                color: i < filled ? color : _boardDark,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ComboMark extends StatelessWidget {
  final int combo;

  const _ComboMark({required this.combo});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(combo),
      tween: Tween(begin: 1.5, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_fire_department_rounded,
            color: _chalkYellow,
            size: 18,
          ),
          Text(
            'x$combo',
            style: const TextStyle(
              color: _chalkYellow,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

/// Yoğun saat sürerken görünen ikaz şeridi.
class _RushStrip extends StatelessWidget {
  final int seconds;

  const _RushStrip({required this.seconds});

  @override
  Widget build(BuildContext context) {
    final s = context.s;

    return IgnorePointer(
      child: CustomPaint(
        painter: const _HazardPainter(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            color: AppColors.ink,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.bolt_rounded,
                  color: AppColors.accent,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  '${s.rushLeft(seconds)}  x2',
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    letterSpacing: 0.8,
                    fontFeatures: [FontFeature.tabularFigures()],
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

/// Sarı-siyah çapraz ikaz bandı.
class _HazardPainter extends CustomPainter {
  const _HazardPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipRect(rect);
    canvas.drawRect(rect, Paint()..color = AppColors.accent);
    final dark = Paint()..color = AppColors.ink;
    const w = 10.0;
    for (var x = -size.height; x < size.width + size.height; x += w * 2) {
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + w, size.height)
        ..lineTo(x + w + size.height, 0)
        ..lineTo(x + size.height, 0)
        ..close();
      canvas.drawPath(path, dark);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HazardPainter oldDelegate) => false;
}
