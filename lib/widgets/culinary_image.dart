import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Displays a bundled dish asset image with graceful error fallback.
class CulinaryImage extends StatelessWidget {
  const CulinaryImage({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.iconSize = 36,
  });

  final String imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);

    Widget child = Image.asset(
      imagePath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: width,
          height: height,
          color: palette.soft,
          alignment: Alignment.center,
          child: Icon(
            Icons.restaurant_rounded,
            size: iconSize,
            color: palette.hi,
          ),
        );
      },
    );

    if (borderRadius != null) {
      child = ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }
}
