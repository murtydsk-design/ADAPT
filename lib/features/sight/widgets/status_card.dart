import 'package:flutter/material.dart';
import '../../../core/theme/spatial_theme.dart';

class StatusCard extends StatelessWidget {
  final String statusText;
  final Color activeColor;

  const StatusCard({
    super.key,
    required this.statusText,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        minHeight: 56,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: activeColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: activeColor,
          width: 1.5,
        ),
        boxShadow: SpatialColors.ambientShadow,
      ),
      child: Center(
        child: Text(
          statusText,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: SpatialColors.deepGreen,
          ),
        ),
      ),
    );
  }
}
