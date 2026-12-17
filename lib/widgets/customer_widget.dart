import 'dart:async';

import 'package:flutter/material.dart';

import '../models/customer.dart';

/// Müşterinin idle animasyonu: kareler arasında geçiş + hafif zıplama.
class CustomerWidget extends StatefulWidget {
  final Customer customer;
  final double size;

  const CustomerWidget({super.key, required this.customer, this.size = 96});

  @override
  State<CustomerWidget> createState() => _CustomerWidgetState();
}

class _CustomerWidgetState extends State<CustomerWidget> {
  Timer? _timer;
  int _currentFrame = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 550), (_) {
      if (!mounted) return;
      setState(() {
        _currentFrame = (_currentFrame + 1) % widget.customer.idleFrames.length;
      });
    });
  }

  @override
  void didUpdateWidget(covariant CustomerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.customer.id != widget.customer.id) {
      _currentFrame = 0;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frames = widget.customer.idleFrames;
    final frame = frames[_currentFrame % frames.length];

    return CustomerSprite(
      frame: frame,
      size: widget.size,
      lifted: _currentFrame.isOdd,
    );
  }
}

/// Müşteri sprite'larını sabit piksel ölçeğinde çizer.
///
/// Kareler 32-36 px genişliğinde, 36 px yüksekliğinde; yüksekliğe göre
/// ölçeklenip sola hizalanınca kareler arası boyut zıplaması olmaz.
class CustomerSprite extends StatelessWidget {
  final String frame;
  final double size;
  final bool lifted;
  final bool showShadow;

  const CustomerSprite({
    super.key,
    required this.frame,
    required this.size,
    this.lifted = false,
    this.showShadow = true,
  });

  // Sprite ızgarası (piksel)
  static const double _grid = 36;
  static const double _feetY = 28.5;
  static const double _centerX = 16.5;

  @override
  Widget build(BuildContext context) {
    final k = size / _grid;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (showShadow)
            Positioned(
              left: (_centerX - 8) * k,
              top: (_feetY - 1.2) * k,
              child: Container(
                width: 16 * k,
                height: 3 * k,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            left: 0,
            top: lifted ? -k : 0,
            width: size,
            height: size,
            child: Image.asset(
              frame,
              fit: BoxFit.fitHeight,
              alignment: Alignment.topLeft,
              filterQuality: FilterQuality.none,
              isAntiAlias: false,
              gaplessPlayback: true,
            ),
          ),
        ],
      ),
    );
  }
}
