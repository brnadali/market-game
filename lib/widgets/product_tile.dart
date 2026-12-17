import 'dart:math';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../models/cosmetic.dart';
import '../models/product.dart';
import 'ui/pixel_image.dart';

enum TileFeedback { none, correct, wrong }

/// Raftaki tek bir ürün yuvası.
///
/// Dokunma `onTapDown` anında işlenir: hızlı oyunda gecikme olmasın ve
/// grid yenilense bile basılan ürün sayılsın.
class ProductTile extends StatefulWidget {
  final Product product;
  final ShelfSkin skin;
  final bool enabled;
  final VoidCallback onTap;
  final double size;

  /// Son geri bildirimin türü ve her yeni dokunuşta artan kimliği.
  final TileFeedback feedback;
  final int feedbackId;
  final int scoreDelta;

  const ProductTile({
    super.key,
    required this.product,
    required this.skin,
    required this.enabled,
    required this.onTap,
    required this.size,
    this.feedback = TileFeedback.none,
    this.feedbackId = 0,
    this.scoreDelta = 0,
  });

  @override
  State<ProductTile> createState() => _ProductTileState();
}

class _ProductTileState extends State<ProductTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fx = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  bool _pressed = false;

  @override
  void didUpdateWidget(covariant ProductTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.feedbackId != oldWidget.feedbackId &&
        widget.feedback != TileFeedback.none) {
      _fx.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _fx.dispose();
    super.dispose();
  }

  void _down(TapDownDetails _) {
    if (!widget.enabled) return;
    setState(() => _pressed = true);
    widget.onTap();
  }

  void _release() {
    if (_pressed) setState(() => _pressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final radius = size * 0.2;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _down,
      onTapUp: (_) => _release(),
      onTapCancel: _release,
      child: AnimatedScale(
        scale: _pressed ? 0.9 : 1,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: AnimatedBuilder(
          animation: _fx,
          builder: (context, child) {
            final t = _fx.value;
            final active = _fx.isAnimating || (t > 0 && t < 1);
            final isWrong = widget.feedback == TileFeedback.wrong;

            final fade = active ? (1 - t) : 0.0;
            final shake = active && isWrong
                ? sin(t * pi * 6) * (1 - t) * size * 0.06
                : 0.0;
            final pop = active && !isWrong ? 1 + sin(t * pi) * 0.06 : 1.0;

            final flashColor = isWrong ? AppColors.danger : AppColors.success;

            return Transform.translate(
              offset: Offset(shake, 0),
              child: Transform.scale(
                scale: pop,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Yuva
                    Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(radius),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            widget.skin.slotShadow,
                            widget.skin.slot,
                            widget.skin.slot,
                          ],
                          stops: const [0, 0.22, 1],
                        ),
                        border: Border.all(
                          color: Color.lerp(
                            widget.skin.woodDark,
                            flashColor,
                            fade,
                          )!,
                          width: 3,
                        ),
                        boxShadow: fade > 0
                            ? [
                                BoxShadow(
                                  color: flashColor.withValues(
                                    alpha: 0.55 * fade,
                                  ),
                                  blurRadius: 16,
                                  spreadRadius: 2,
                                ),
                              ]
                            : null,
                      ),
                      foregroundDecoration: fade > 0
                          ? BoxDecoration(
                              borderRadius: BorderRadius.circular(radius),
                              color: flashColor.withValues(alpha: 0.28 * fade),
                            )
                          : null,
                      alignment: Alignment.center,
                      child: child,
                    ),

                    // Uçan puan
                    if (active && widget.scoreDelta != 0)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: Align(
                            alignment: Alignment(0, -0.2 - t * 1.1),
                            child: Opacity(
                              opacity: (1 - t).clamp(0.0, 1.0),
                              child: Text(
                                widget.scoreDelta > 0
                                    ? '+${widget.scoreDelta}'
                                    : '${widget.scoreDelta}',
                                style: TextStyle(
                                  fontSize: size * 0.3,
                                  fontWeight: FontWeight.w900,
                                  color: flashColor,
                                  shadows: const [
                                    Shadow(color: Colors.white, blurRadius: 4),
                                    Shadow(
                                      color: Colors.white,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 140),
            // Eski ürün hemen kaybolur; üst üste binme (hayalet) olmaz.
            layoutBuilder: (current, previous) =>
                current ?? const SizedBox.shrink(),
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: Tween(begin: 0.6, end: 1.0).animate(
                CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
              ),
              child: FadeTransition(opacity: anim, child: child),
            ),
            child: PixelImage(
              widget.product.imagePath,
              key: ValueKey(widget.product.id),
              width: widget.size * 0.68,
              height: widget.size * 0.68,
            ),
          ),
        ),
      ),
    );
  }
}
