import 'package:flutter/material.dart';

abstract final class AppColors {
  // MUHİT web paleti
  static const Color brand = Color(0xFF051625);
  static const Color mint = Color(0xFF86F2D6);
  static const Color logoMint = Color(0xFF80F3D7);
  static const Color cream = Color(0xFFFFFAF0);
  static const Color onMint = brand;

  // Düğmeler ve seçili öğeler
  static const Color primary = brand;
  static const Color primaryPressed = Color(0xFF15394A);
  static const Color primarySubtle = Color(0xFFE5F8F2);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Açık zeminler ve metinler
  static const Color background = Color(0xFFF5F8FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF10283B);
  static const Color textSecondary = Color(0xFF465D6C);

  // Kenarlıklar
  static const Color border = Color(0xFFDCE5EA);
  static const Color inputBorder = Color(0xFF788C99);
  static const Color placeholder = Color(0xFF586D7B);

  // Pasif bileşenler
  static const Color disabledBackground = Color(0xFFE2E8F0);
  static const Color disabledText = textSecondary;

  // Panel arka planı
  static const Color overlay = Color(0x66051625);

  // Durum renkleri
  static const Color success = Color(0xFF15803D);
  static const Color warning = Color(0xFFB45309);
  static const Color error = Color(0xFFB91C1C);
  static const Color info = Color(0xFF1D4ED8);
  static const Color onError = onPrimary;

  // Durum arka planları
  static const Color successSubtle = Color(0xFFF0FDF4);
  static const Color warningSubtle = Color(0xFFFFF7ED);
  static const Color errorSubtle = Color(0xFFFEF2F2);
  static const Color infoSubtle = Color(0xFFEFF6FF);

  // Harita işaretçileri
  static const Color recommendedPin = Color(0xFF006754);
  static const Color competitorPin = Color(0xFFF97316);
  static const Color propertyPin = Color(0xFF7C3AED);

  // Dinamik analiz çemberi
  static const Color selectedArea = Color(0x1F006754);
  static const Color analysisCircle = recommendedPin;

  // Sohbet ekranı
  static const Color userMessage = primary;
  static const Color assistantMessage = surface;
  static const Color chatBackground = background;

  // Analiz kartları
  static const Color opportunity = recommendedPin;
  static const Color risk = warning;
  static const Color property = propertyPin;

  // Yoğunluk haritası
  static const Color heatmapLow = Color(0xFFCCFBF1);
  static const Color heatmapMediumLow = Color(0xFF5EEAD4);
  static const Color heatmapMedium = Color(0xFF14B8A6);
  static const Color heatmapMediumHigh = recommendedPin;
  static const Color heatmapHigh = Color(0xFF102E35);
}
