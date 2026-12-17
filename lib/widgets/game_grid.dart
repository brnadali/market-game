import 'package:flutter/material.dart';

import '../controllers/game_controller.dart';
import '../models/cosmetic.dart';
import '../models/product.dart';
import 'product_tile.dart';

/// 3x3 market rafı. Ekrana sığacak şekilde kendini ölçekler.
class GameGrid extends StatefulWidget {
  final List<Product> products;
  final ShelfSkin skin;
  final TapResult Function(Product product) onProductTap;
  final bool isPlaying;
  final int Function() scoreDelta;

  const GameGrid({
    super.key,
    required this.products,
    required this.skin,
    required this.onProductTap,
    required this.isPlaying,
    required this.scoreDelta,
  });

  @override
  State<GameGrid> createState() => _GameGridState();
}

class _GameGridState extends State<GameGrid> {
  static const int _columns = 3;
  static const int _rows = 3;

  // Dokunulan yuvanın geri bildirimi (ürün değişse bile yerinde kalır).
  final Map<int, (TileFeedback, int, int)> _feedback = {};
  int _feedbackSerial = 0;

  void _handleTap(int index, Product product) {
    final result = widget.onProductTap(product);
    if (result == TapResult.ignored) return;

    setState(() {
      _feedback[index] = (
        result == TapResult.correct ? TileFeedback.correct : TileFeedback.wrong,
        ++_feedbackSerial,
        widget.scoreDelta(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const framePad = 12.0;
        const border = 4.0;
        const gap = 10.0;
        const plank = 10.0;

        final byWidth =
            (constraints.maxWidth -
                (framePad + border) * 2 -
                gap * (_columns - 1)) /
            _columns;
        final byHeight =
            (constraints.maxHeight -
                (framePad + border) * 2 -
                6 -
                (plank + gap) * _rows) /
            _rows;
        final slot = byWidth < byHeight ? byWidth : byHeight;
        final tile = slot.clamp(40.0, 140.0);

        return Center(
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              framePad,
              framePad,
              framePad,
              framePad - gap,
            ),
            decoration: BoxDecoration(
              color: widget.skin.wood,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: widget.skin.woodDark, width: border),
              boxShadow: [
                BoxShadow(color: widget.skin.woodDark, offset: Offset(0, 6)),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 16,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var r = 0; r < _rows; r++) ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var c = 0; c < _columns; c++) ...[
                        if (c > 0) const SizedBox(width: gap),
                        _buildSlot(r * _columns + c, tile),
                      ],
                    ],
                  ),
                  // Raf tahtası
                  Container(
                    width: tile * _columns + gap * (_columns - 1),
                    height: plank,
                    margin: const EdgeInsets.only(top: 4, bottom: gap - 4),
                    decoration: BoxDecoration(
                      color: widget.skin.woodDark,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSlot(int index, double size) {
    if (index >= widget.products.length) {
      return SizedBox(width: size, height: size);
    }

    final product = widget.products[index];
    final fb = _feedback[index];

    return ProductTile(
      product: product,
      skin: widget.skin,
      size: size,
      enabled: widget.isPlaying,
      feedback: fb?.$1 ?? TileFeedback.none,
      feedbackId: fb?.$2 ?? 0,
      scoreDelta: fb?.$3 ?? 0,
      onTap: () => _handleTap(index, product),
    );
  }
}
