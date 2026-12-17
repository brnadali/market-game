import 'package:flutter/material.dart';

/// Piksel tarzı hazine sandığı. [open] iken kapak kalkar, içi parlar.
class ChestIcon extends StatelessWidget {
  final double size;
  final bool open;
  final bool dimmed;

  const ChestIcon({
    super.key,
    this.size = 40,
    this.open = false,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ChestPainter(open: open, dimmed: dimmed),
      ),
    );
  }
}

class _ChestPainter extends CustomPainter {
  final bool open;
  final bool dimmed;

  const _ChestPainter({required this.open, required this.dimmed});

  @override
  void paint(Canvas canvas, Size size) {
    // 16x16 ızgara
    final u = size.width / 16;
    Rect r(double x, double y, double w, double h) =>
        Rect.fromLTWH(x * u, y * u, w * u, h * u);

    final wood = dimmed ? const Color(0xFFB9A792) : const Color(0xFFB8743F);
    final woodDark = dimmed ? const Color(0xFF8D7C69) : const Color(0xFF7C4A22);
    final band = dimmed ? const Color(0xFFA0968A) : const Color(0xFFE0A526);
    final bandDark = dimmed ? const Color(0xFF7D746A) : const Color(0xFF9C6F0E);
    const outline = Color(0xFF3B2618);

    final p = Paint();
    void fill(Rect rect, Color c) => canvas.drawRect(rect, p..color = c);

    if (open) {
      // Parıltı
      fill(r(4, 4, 8, 3), const Color(0xFFFFE9A6));
      fill(r(6, 2, 4, 2), const Color(0xFFFFF5D1));
      // Kalkık kapak (arkada)
      fill(r(1, 1, 14, 4), outline);
      fill(r(2, 2, 12, 2), woodDark);
    }

    // Gövde
    fill(r(1, 7, 14, 8), outline);
    fill(r(2, 8, 12, 6), wood);
    fill(r(2, 12, 12, 2), woodDark);
    // Gövde bantları
    fill(r(4, 8, 1, 6), band);
    fill(r(11, 8, 1, 6), band);

    if (!open) {
      // Kapak
      fill(r(1, 3, 14, 5), outline);
      fill(r(2, 4, 12, 3), wood);
      fill(r(2, 4, 12, 1), const Color(0x33FFFFFF));
      fill(r(4, 4, 1, 3), band);
      fill(r(11, 4, 1, 3), band);
    } else {
      // İçerideki altın
      fill(r(2, 7, 12, 1), const Color(0xFFFFD166));
    }

    // Kilit
    fill(r(7, open ? 8 : 6, 2, 3), outline);
    fill(r(7, open ? 8 : 6, 2, 2), band);
    fill(r(7.5, open ? 9 : 7, 1, 1), bandDark);
  }

  @override
  bool shouldRepaint(covariant _ChestPainter oldDelegate) =>
      oldDelegate.open != open || oldDelegate.dimmed != dimmed;
}
