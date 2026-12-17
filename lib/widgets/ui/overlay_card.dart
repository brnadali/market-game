import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/strings.dart';

/// Oyun üstü pencereler (duraklat, level bitti, game over) için ortak kart.
class OverlayCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final List<Widget> children;

  const OverlayCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.children,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 40),
                padding: const EdgeInsets.fromLTRB(22, 52, 22, 22),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColors.cardBorder, width: 3),
                  boxShadow: [
                    const BoxShadow(
                      color: AppColors.cardBorder,
                      offset: Offset(0, 6),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                        color: AppColors.ink,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.inkSoft,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    ...children,
                  ],
                ),
              ),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.card, width: 5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 44),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pencere içindeki "SKOR 42" gibi satırlar.
class OverlayStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? color;
  final bool big;

  const OverlayStat({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.color,
    this.big = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: big ? 14 : 10),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 2),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: color ?? AppColors.inkSoft, size: 22),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.inkSoft,
                letterSpacing: 0.4,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: big ? 30 : 18,
              fontWeight: FontWeight.w900,
              color: color ?? AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// "YENİ REKOR!" şeridi.
class NewRecordBanner extends StatelessWidget {
  const NewRecordBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.elasticOut,
      builder: (context, s, child) => Transform.scale(scale: s, child: child),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.accentDark, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events_rounded, color: AppColors.ink),
            const SizedBox(width: 6),
            Text(
              context.s.newRecord,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 16,
                letterSpacing: 1,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 0-3 yıldız gösterimi. [animate] açıksa yıldızlar sırayla belirir.
class StarRow extends StatelessWidget {
  final int stars;
  final double size;
  final bool animate;

  const StarRow({
    super.key,
    required this.stars,
    this.size = 44,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: size * 0.06),
            child: animate
                ? TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Duration(milliseconds: 350 + i * 220),
                    curve: Interval(i * 0.25, 1, curve: Curves.elasticOut),
                    builder: (context, t, child) =>
                        Transform.scale(scale: t, child: child),
                    child: _star(i < stars),
                  )
                : _star(i < stars),
          ),
      ],
    );
  }

  Widget _star(bool on) => Icon(
    Icons.star_rounded,
    size: size,
    color: on ? AppColors.accent : AppColors.cardBorder,
    shadows: on
        ? const [Shadow(color: AppColors.accentDark, offset: Offset(0, 3))]
        : null,
  );
}
