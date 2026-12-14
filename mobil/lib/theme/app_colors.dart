import 'package:flutter/material.dart';

abstract final class AppColors {
  // Ana renkler
  static const Color primary = Color(0xFF0F766E);
  static const Color primaryPressed = Color(0xFF115E59);
  static const Color primarySubtle = Color(0xFFF0FDFA);

  // Arka plan ve kartlar
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);

  // Metin renkleri
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);

  // Kenarlıklar
  static const Color border = Color(0xFFE2E8F0);
  static const Color inputBorder = Color(0xFF64748B);

  // Durum renkleri
  static const Color success = Color(0xFF15803D);
  static const Color warning = Color(0xFFB45309);
  static const Color error = Color(0xFFB91C1C);
  static const Color info = Color(0xFF1D4ED8);

  // Durum arka planları
  static const Color successSubtle = Color(0xFFF0FDF4);
  static const Color warningSubtle = Color(0xFFFFFBEB);
  static const Color errorSubtle = Color(0xFFFEF2F2);
  static const Color infoSubtle = Color(0xFFEFF6FF);

  // Pasif bileşenler
  static const Color disabledBackground = Color(0xFFE2E8F0);
  static const Color disabledText = Color(0xFF475569);
  static const Color placeholder = Color(0xFF64748B);

  // Buton metinleri
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onError = Color(0xFFFFFFFF);

  // Modal ve panel arka planı
  static const Color overlay = Color(0x660F172A);

  // Harita fırsat yoğunluğu renkleri
  static const Color heatmapLow = Color(0xFFCCFBF1);
  static const Color heatmapMediumLow = Color(0xFF5EEAD4);
  static const Color heatmapMedium = Color(0xFF14B8A6);
  static const Color heatmapMediumHigh = Color(0xFF0F766E);
  static const Color heatmapHigh = Color(0xFF134E4A);

  // Seçili analiz alanı
  static const Color selectedArea = Color(0x1F0F766E);
}
