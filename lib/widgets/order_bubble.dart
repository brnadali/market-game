import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../models/order_item.dart';
import '../models/product.dart';
import 'ui/pixel_image.dart';

class OrderBubble extends StatelessWidget {
  final List<OrderItem> order;
  final Product? forbiddenProduct;
  final String orderLabel;
  final String dontTouchLabel;

  /// VIP siparişi: altın çerçeve ve "x2" etiketi.
  final bool vip;

  const OrderBubble({
    super.key,
    required this.order,
    required this.forbiddenProduct,
    required this.orderLabel,
    required this.dontTouchLabel,
    this.vip = false,
  });

  @override
  Widget build(BuildContext context) {
    final done = order.where((i) => i.completed).length;

    return CustomPaint(
      painter: _BubblePainter(
        border: vip ? AppColors.accentDark : AppColors.cardBorder,
        fill: vip ? const Color(0xFFFFF8E1) : AppColors.card,
        strokeWidth: vip ? 3 : 2,
      ),
      child: Padding(
        // Sol tarafta kuyruk için boşluk.
        padding: const EdgeInsets.fromLTRB(20, 10, 10, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --------------------------------------------------
            // SİPARİŞ
            // --------------------------------------------------
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        orderLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          color: AppColors.inkSoft,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Text(
                        '$done/${order.length}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          color: AppColors.success,
                        ),
                      ),
                      if (vip) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          color: AppColors.accentDark,
                          child: const Text(
                            'VIP x2',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: [
                      for (final item in order) _OrderSlot(item: item),
                    ],
                  ),
                ],
              ),
            ),

            // --------------------------------------------------
            // YASAKLI ÜRÜN
            // --------------------------------------------------
            if (forbiddenProduct != null) ...[
              Container(
                width: 2,
                height: 64,
                margin: const EdgeInsets.symmetric(horizontal: 7),
                color: AppColors.cardBorder,
              ),
              _ForbiddenSlot(product: forbiddenProduct!, label: dontTouchLabel),
            ],
          ],
        ),
      ),
    );
  }
}

class _OrderSlot extends StatelessWidget {
  final OrderItem item;

  const _OrderSlot({required this.item});

  @override
  Widget build(BuildContext context) {
    final completed = item.completed;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: completed ? const Color(0xFFE3F4E6) : AppColors.cream,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: completed ? AppColors.success : AppColors.cardBorder,
          width: 2,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: completed ? 0.35 : 1,
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: PixelImage(item.product.imagePath),
            ),
          ),
          if (completed)
            const Icon(Icons.check_rounded, color: AppColors.success, size: 26),
        ],
      ),
    );
  }
}

class _ForbiddenSlot extends StatelessWidget {
  final Product product;
  final String label;

  const _ForbiddenSlot({required this.product, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.danger,
            fontWeight: FontWeight.w900,
            fontSize: 11,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: const Color(0xFFFDE7E7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.danger, width: 2),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.all(5),
                child: PixelImage(product.imagePath),
              ),
              Icon(
                Icons.block_rounded,
                size: 40,
                color: AppColors.danger.withValues(alpha: 0.75),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Sol tarafı müşteriye bakan kuyruklu konuşma balonu.
class _BubblePainter extends CustomPainter {
  final Color border;
  final Color fill;
  final double strokeWidth;

  const _BubblePainter({
    required this.border,
    required this.fill,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const tail = 12.0;
    const r = 18.0;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(tail, 0, size.width - tail, size.height),
      const Radius.circular(r),
    );

    final midY = size.height * 0.62;
    final tailPath = Path()
      ..moveTo(tail + 2, midY - 10)
      ..lineTo(0, midY + 4)
      ..lineTo(tail + 2, midY + 8)
      ..close();
    final path = Path.combine(
      PathOperation.union,
      Path()..addRRect(body),
      tailPath,
    );

    canvas.drawShadow(path, Colors.black, 3, false);
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
  }

  @override
  bool shouldRepaint(covariant _BubblePainter oldDelegate) =>
      oldDelegate.border != border ||
      oldDelegate.fill != fill ||
      oldDelegate.strokeWidth != strokeWidth;
}
