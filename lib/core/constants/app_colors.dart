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

  static const Color tableEmpty = Color(0xFF2E7D32);
  static const Color tableOccupied = Color(0xFFD32F2F);
  static const Color tableNeedsCleaning = Color(0xFFF57C00);

  static const Color debugPersonBox = Color(0xFF00E5FF);
  static const Color debugPersonInside = Color(0xFFFF1744);
  static const Color debugOtherBox = Color(0xFFFFB300);
  static const Color zoneDraft = Color(0xFF03DAC6);

  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);

  static Color withValue(Color color, double value) {
    final hslColor = HSLColor.fromColor(color);
    return hslColor.withLightness(value).toColor();
  }
}
