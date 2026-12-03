import 'dart:ui';
import 'package:flutter/material.dart';
import 'spatial_colors.dart';

class SpatialGlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double blurAmount;
  final double borderRadius;
  final Color? borderColor;

  const SpatialGlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16.0),
    this.margin = EdgeInsets.zero,
    this.blurAmount = 10.0,
    this.borderRadius = 16.0,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurAmount, sigmaY: blurAmount),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: borderColor ?? SpatialColors.softBorder,
                width: 1.2,
              ),
              boxShadow: SpatialColors.ambientShadow,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
