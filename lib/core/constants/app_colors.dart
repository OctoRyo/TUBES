import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF6200EE);
  static const Color primaryDark = Color(0xFF3700B3);
  static const Color accent = Color(0xFF03DAC6);

  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color error = Color(0xFFB00020);

  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textWhite = Color(0xFFFFFFFF);

  static const Color detectionBoxPerson = Color(0xFF4CAF50);
  static const Color detectionBoxBag = Color(0xFFFF9800);
  static const Color detectionBoxDefault = Color(0xFF2196F3);

  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);

  static const Color connected = Color(0xFF4CAF50);
  static const Color disconnected = Color(0xFFB00020);

  static Color withValue(Color color, double value) {
    final hslColor = HSLColor.fromColor(color);
    return hslColor.withLightness(value).toColor();
  }
}
