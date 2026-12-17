import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../../controllers/game_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../models/cosmetic.dart';

/// Market zemini: yumuşak, düşük kontrastlı dama karo deseni.
class GameBackground extends StatelessWidget {
  final Widget child;

  const GameBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final skin = context.select<GameController, FloorSkin>((c) => c.floorSkin);

    return DecoratedBox(
      decoration: BoxDecoration(color: skin.base),
      child: CustomPaint(painter: _FloorPainter(skin), child: child),
    );
  }
}

class _FloorPainter extends CustomPainter {
  final FloorSkin skin;

  const _FloorPainter(this.skin);

  @override
  void paint(Canvas canvas, Size size) {
    const tile = 44.0;
    final paint = Paint()..color = skin.tile;

    final cols = (size.width / tile).ceil();
    final rows = (size.height / tile).ceil();

    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        if ((x + y).isEven) continue;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x * tile + 2, y * tile + 2, tile - 4, tile - 4),
            const Radius.circular(8),
          ),
          paint,
        );
      }
    }

    // Üstten hafif ışık
    final glow = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x66FFFFFF), Color(0x00FFFFFF)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.5));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height * 0.5), glow);
  }

  @override
  bool shouldRepaint(covariant _FloorPainter oldDelegate) =>
      oldDelegate.skin.id != skin.id;
}

/// Market tentesi: kırmızı-beyaz çizgili, alt kenarı dalgalı.
class Awning extends StatelessWidget {
  final double height;
  final Color color;
  final int stripes;

  const Awning({
    super.key,
    this.height = 64,
    this.color = AppColors.primary,
    this.stripes = 8,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _AwningPainter(color, stripes)),
    );
  }
}

class _AwningPainter extends CustomPainter {
  final Color color;
  final int stripes;

  const _AwningPainter(this.color, this.stripes);

  @override
  void paint(Canvas canvas, Size size) {
    final stripeW = size.width / stripes;
    final scallop = stripeW / 2;
    final bodyH = size.height - scallop;

    for (var i = 0; i < stripes; i++) {
      final paint = Paint()..color = i.isEven ? color : AppColors.cream;

      final left = i * stripeW;
      final path = Path()
        ..moveTo(left, 0)
        ..lineTo(left + stripeW, 0)
        ..lineTo(left + stripeW, bodyH)
        ..arcToPoint(Offset(left, bodyH), radius: Radius.circular(scallop))
        ..close();

      canvas.drawPath(path, paint);
    }

    // Alt gölge çizgisi
    final shadow = Paint()
      ..color = const Color(0x22000000)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var i = 0; i < stripes; i++) {
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(i * stripeW + scallop, bodyH),
          radius: scallop,
        ),
        0,
        3.14159,
        false,
        shadow,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AwningPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.stripes != stripes;
}
