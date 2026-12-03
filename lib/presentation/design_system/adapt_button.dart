import 'package:flutter/material.dart';
import 'spatial_colors.dart';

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
