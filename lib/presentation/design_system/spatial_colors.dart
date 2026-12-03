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
