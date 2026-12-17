import 'package:flutter/material.dart';

/// Müşterinin sabır göstergesi (Level 11+). Parçalı, renk değiştiren bar.
class PatienceBar extends StatelessWidget {
  final ValueNotifier<double> patience;
  final double width;

  const PatienceBar({super.key, required this.patience, required this.width});

  static const int _segments = 8;

  static Color _colorFor(double v) {
    if (v > 0.6) return const Color(0xFF43A047);
    if (v > 0.3) return const Color(0xFFF9A825);
    return const Color(0xFFE53935);
  }

  static IconData _iconFor(double v) {
    if (v > 0.6) return Icons.sentiment_satisfied_rounded;
    if (v > 0.3) return Icons.sentiment_neutral_rounded;
    return Icons.sentiment_very_dissatisfied_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: patience,
      builder: (context, value, _) {
        final color = _colorFor(value);
        final filled = (value * _segments).ceil().clamp(0, _segments);
        final shake = value <= 0.3
            ? (DateTime.now().millisecond ~/ 100).isEven
            : false;

        return Transform.translate(
          offset: Offset(shake ? 1.5 : 0, 0),
          child: SizedBox(
            width: width,
            child: Row(
              children: [
                Icon(_iconFor(value), size: 18, color: color),
                const SizedBox(width: 4),
                Expanded(
                  child: Container(
                    height: 12,
                    padding: const EdgeInsets.all(2),
                    color: const Color(0xFF3B2618),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < _segments; i++) ...[
                          if (i > 0) const SizedBox(width: 2),
                          Expanded(
                            child: ColoredBox(
                              color: i < filled
                                  ? color
                                  : const Color(0xFF5A4232),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
