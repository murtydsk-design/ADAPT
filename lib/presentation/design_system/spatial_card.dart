import 'package:flutter/material.dart';
import 'spatial_colors.dart';

class SpatialCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color backgroundColor;
  final Color? borderColor;
  final double borderWidth;
  final double borderRadius;

  const SpatialCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16.0),
    this.margin = EdgeInsets.zero,
    this.backgroundColor = SpatialColors.whiteSurface,
    this.borderColor,
    this.borderWidth = 1.0,
    this.borderRadius = 14.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? SpatialColors.softBorder,
          width: borderWidth,
        ),
        boxShadow: SpatialColors.ambientShadow,
      ),
      child: child,
    );
  }
}
