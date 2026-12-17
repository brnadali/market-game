import 'package:flutter/material.dart';

/// Piksel-art assetleri bulanıklaştırmadan çizer.
class PixelImage extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;

  const PixelImage(
    this.path, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.none,
      isAntiAlias: false,
      gaplessPlayback: true,
    );
  }
}
