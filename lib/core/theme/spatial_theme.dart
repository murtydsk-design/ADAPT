import 'dart:ui';
import 'package:flutter/material.dart';

class SpatialColors {
  static const primaryGreen = Color(0xFF078516);
  static const deepGreen = Color(0xFF12281A);
  static const mutedSage = Color(0xFFEAF0E8);
  static const warmBackground = Color(0xFFF7F8F5);
  static const whiteSurface = Color(0xFFFFFFFF);
  static const softBorder = Color(0xFFE2E8E0);
  static const mutedText = Color(0xFF667067);
  static const yellowAccent = Color(0xFFFFC926);
  static const criticalRed = Color(0xFFC62828);
  static const warningOrange = Color(0xFFD84315);

  static final ambientShadow = [
    BoxShadow(
      color: deepGreen.withValues(alpha: 0.06),
      blurRadius: 18,
      offset: const Offset(0, 6),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: deepGreen.withValues(alpha: 0.02),
      blurRadius: 4,
      offset: const Offset(0, 2),
      spreadRadius: 0,
    ),
  ];
}

enum AdaptButtonStyle { primary, secondary, destructive, outline }

class AdaptButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final AdaptButtonStyle style;
  final double height;
  final bool isFullWidth;

  const AdaptButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.style = AdaptButtonStyle.primary,
    this.height = 48.0,
    this.isFullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    BorderSide border = BorderSide.none;

    switch (style) {
      case AdaptButtonStyle.primary:
        bg = SpatialColors.primaryGreen;
        fg = Colors.white;
        break;
      case AdaptButtonStyle.secondary:
        bg = SpatialColors.mutedSage;
        fg = SpatialColors.deepGreen;
        border = const BorderSide(color: SpatialColors.primaryGreen, width: 1.0);
        break;
      case AdaptButtonStyle.destructive:
        bg = SpatialColors.criticalRed;
        fg = Colors.white;
        break;
      case AdaptButtonStyle.outline:
        bg = Colors.white;
        fg = SpatialColors.deepGreen;
        border = const BorderSide(color: SpatialColors.softBorder, width: 1.5);
        break;
    }

    if (onPressed == null) {
      bg = SpatialColors.softBorder;
      fg = SpatialColors.mutedText;
      border = BorderSide.none;
    }

    final buttonWidget = Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: border != BorderSide.none ? Border.fromBorderSide(border) : null,
          ),
          child: Row(
            mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: fg,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (isFullWidth) {
      return SizedBox(width: double.infinity, child: buttonWidget);
    }
    return buttonWidget;
  }
}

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

class SpatialBadge extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;
  final Color textColor;
  final Color? borderColor;

  const SpatialBadge({
    super.key,
    required this.label,
    this.icon,
    required this.color,
    this.textColor = Colors.white,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: textColor,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
